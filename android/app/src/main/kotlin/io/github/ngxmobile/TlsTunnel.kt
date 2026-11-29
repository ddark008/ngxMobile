package io.github.ngxmobile

import android.content.ContentProvider
import android.content.ContentValues
import android.content.Context
import android.database.Cursor
import android.net.Uri
import android.security.KeyChain
import android.util.Base64
import android.util.Log
import org.json.JSONArray
import org.json.JSONObject
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.InputStream
import java.io.OutputStream
import java.net.InetAddress
import java.net.ServerSocket
import java.net.Socket
import java.security.KeyStore
import java.security.Principal
import java.security.PrivateKey
import java.security.SecureRandom
import java.security.cert.X509Certificate
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.Executors
import javax.net.ssl.HttpsURLConnection
import javax.net.ssl.KeyManager
import javax.net.ssl.SSLContext
import javax.net.ssl.SSLSocket
import javax.net.ssl.TrustManager
import javax.net.ssl.TrustManagerFactory
import javax.net.ssl.X509KeyManager
import javax.net.ssl.X509TrustManager

/**
 * Local TLS tunnel for client certificates from the Android system
 * credential store (KeyChain). Their private keys usually cannot be exported
 * (hardware-backed), so Dart's TLS stack cannot use them – Android has to do
 * the handshake.
 *
 * Dart connects to `127.0.0.1:<port>` (see `lib/data/api/tls.dart`), sends one
 * JSON line `{secret, host, port, alias, trustSystem, fingerprints, ca}`, and
 * receives one status line:
 *  - `OK` – from now on the socket carries plain HTTP to the server,
 *  - `CERT {json}` – the server certificate is not trusted (details for the
 *    trust dialog),
 *  - `ERR <code> <message>` – e.g. `KEYCHAIN` when access was revoked.
 *
 * The tunnel only listens on loopback and requires a random secret that is
 * written to the app-private `files/tls_tunnel.json`, so other apps cannot
 * use it to borrow the client certificate.
 */
object TlsTunnel {
    private const val TAG = "TlsTunnel"
    const val INFO_FILE = "tls_tunnel.json"

    private val pool = Executors.newCachedThreadPool { r -> Thread(r, "tls-tunnel").apply { isDaemon = true } }
    private val keyCache = ConcurrentHashMap<String, Pair<PrivateKey, Array<X509Certificate>>>()
    private var server: ServerSocket? = null
    private lateinit var appContext: Context
    private lateinit var secret: String

    @Synchronized
    fun start(context: Context) {
        if (server != null) return
        appContext = context.applicationContext
        secret = ByteArray(24).also { SecureRandom().nextBytes(it) }
            .joinToString("") { "%02x".format(it) }
        val socket = ServerSocket(0, 16, InetAddress.getByName("127.0.0.1"))
        server = socket
        File(appContext.filesDir, INFO_FILE).writeText(
            JSONObject().put("port", socket.localPort).put("secret", secret).toString(),
        )
        pool.execute {
            while (!socket.isClosed) {
                val client = runCatching { socket.accept() }.getOrNull() ?: continue
                pool.execute { serve(client) }
            }
        }
    }

    /** Drops cached keys (e.g. after the user picked another certificate). */
    fun clearKeys() = keyCache.clear()

    private fun readLine(input: InputStream): String? {
        val buffer = ByteArrayOutputStream()
        while (buffer.size() < 256 * 1024) {
            val b = input.read()
            if (b < 0) return null
            if (b == '\n'.code) return buffer.toString(Charsets.UTF_8.name())
            buffer.write(b)
        }
        return null
    }

    private fun serve(client: Socket) {
        var upstream: SSLSocket? = null
        try {
            client.soTimeout = 30_000
            val input = client.getInputStream()
            val output = client.getOutputStream()
            val request = JSONObject(readLine(input) ?: return)
            if (request.optString("secret") != secret) return
            val host = request.getString("host")
            val port = request.getInt("port")
            val alias = request.optString("alias").ifEmpty { null }
            val trustSystem = request.optBoolean("trustSystem", true)
            val fingerprints = request.optJSONArray("fingerprints").toStrings()
            val ca = request.optString("ca").ifEmpty { null }?.let { Base64.decode(it, Base64.DEFAULT) }

            val keyManagers: Array<KeyManager>? = alias?.let {
                val material = try {
                    keyMaterial(it)
                } catch (e: Exception) {
                    status(output, "ERR KEYCHAIN ${e.message ?: e.javaClass.simpleName}")
                    return
                }
                arrayOf(SingleKeyManager(it, material.first, material.second))
            }
            val recorder = RecordingTrustManager()
            val ssl = SSLContext.getInstance("TLS")
            ssl.init(keyManagers, arrayOf<TrustManager>(recorder), null)
            val socket = ssl.socketFactory.createSocket(host, port) as SSLSocket
            upstream = socket
            socket.soTimeout = 30_000
            try {
                socket.startHandshake()
            } catch (e: Exception) {
                status(output, "ERR HANDSHAKE ${e.message ?: e.javaClass.simpleName}")
                return
            }
            val chain = recorder.chain ?: socket.session.peerCertificates.filterIsInstance<X509Certificate>()
                .toTypedArray()
            val leaf = chain.firstOrNull() ?: run {
                status(output, "ERR HANDSHAKE no certificate")
                return
            }
            val pinned = fingerprints.contains(TlsMaterial.fingerprint(leaf.encoded))
            val trusted = pinned || (
                (trustedBySystem(chain, trustSystem) || trustedByCa(chain, ca)) &&
                    HttpsURLConnection.getDefaultHostnameVerifier().verify(host, socket.session)
                )
            if (!trusted) {
                status(output, "CERT ${describe(leaf, host)}")
                return
            }
            status(output, "OK")
            client.soTimeout = 0
            socket.soTimeout = 0
            val up = socket
            pool.execute { pipe(up.inputStream, output, client, up) }
            pipe(input, up.outputStream, client, up)
        } catch (e: Exception) {
            Log.w(TAG, "Tunnel failed: ${e.javaClass.simpleName}")
            runCatching { client.close() }
            runCatching { upstream?.close() }
        }
    }

    private fun status(output: OutputStream, line: String) {
        output.write("$line\n".toByteArray(Charsets.UTF_8))
        output.flush()
    }

    private fun pipe(from: InputStream, to: OutputStream, a: Socket, b: Socket) {
        val buffer = ByteArray(32 * 1024)
        try {
            while (true) {
                val n = from.read(buffer)
                if (n < 0) break
                to.write(buffer, 0, n)
                to.flush()
            }
        } catch (_: Exception) {
        } finally {
            runCatching { a.close() }
            runCatching { b.close() }
        }
    }

    private fun keyMaterial(alias: String): Pair<PrivateKey, Array<X509Certificate>> =
        keyCache.getOrPut(alias) {
            val key = KeyChain.getPrivateKey(appContext, alias)
                ?: throw IllegalStateException("No access to \"$alias\"")
            val chain = KeyChain.getCertificateChain(appContext, alias)
                ?: throw IllegalStateException("No certificate for \"$alias\"")
            key to chain
        }

    private fun trustedBySystem(chain: Array<X509Certificate>, enabled: Boolean): Boolean {
        if (!enabled) return false
        return runCatching {
            val factory = TrustManagerFactory.getInstance(TrustManagerFactory.getDefaultAlgorithm())
            factory.init(null as KeyStore?)
            factory.trustManagers.filterIsInstance<X509TrustManager>().first()
                .checkServerTrusted(chain, chain.first().publicKey.algorithm.let { if (it == "EC") "ECDHE_ECDSA" else "ECDHE_RSA" })
            true
        }.getOrDefault(false)
    }

    private fun trustedByCa(chain: Array<X509Certificate>, ca: ByteArray?): Boolean {
        if (ca == null) return false
        val authorities = runCatching { TlsMaterial.parseCertificates(ca) }.getOrNull().orEmpty()
        return chain.any { cert ->
            authorities.any { authority ->
                runCatching {
                    cert.checkValidity()
                    cert.verify(authority.publicKey)
                    true
                }.getOrDefault(false)
            }
        }
    }

    private fun describe(cert: X509Certificate, host: String): String {
        val iso = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'", Locale.US).apply { timeZone = TimeZone.getTimeZone("UTC") }
        return JSONObject()
            .put("host", host)
            .put("fingerprint", TlsMaterial.fingerprint(cert.encoded))
            .put("subject", cert.subjectX500Principal.name)
            .put("issuer", cert.issuerX500Principal.name)
            .put("validFrom", iso.format(cert.notBefore))
            .put("validUntil", iso.format(cert.notAfter))
            .toString()
    }

    private fun JSONArray?.toStrings(): List<String> =
        if (this == null) emptyList() else (0 until length()).map { optString(it) }

    /** Accepts every chain during the handshake; the checks happen afterwards, before any data flows. */
    private class RecordingTrustManager : X509TrustManager {
        var chain: Array<X509Certificate>? = null

        override fun checkClientTrusted(chain: Array<X509Certificate>, authType: String) =
            throw UnsupportedOperationException()

        override fun checkServerTrusted(chain: Array<X509Certificate>, authType: String) {
            this.chain = chain
        }

        override fun getAcceptedIssuers(): Array<X509Certificate> = emptyArray()
    }

    private class SingleKeyManager(
        private val alias: String,
        private val key: PrivateKey,
        private val chain: Array<X509Certificate>,
    ) : X509KeyManager {
        override fun chooseClientAlias(keyType: Array<out String>?, issuers: Array<out Principal>?, socket: Socket?) = alias
        override fun getCertificateChain(alias: String?) = chain
        override fun getPrivateKey(alias: String?) = key
        override fun getClientAliases(keyType: String?, issuers: Array<out Principal>?) = arrayOf(alias)
        override fun getServerAliases(keyType: String?, issuers: Array<out Principal>?) = null
        override fun chooseServerAlias(keyType: String?, issuers: Array<out Principal>?, socket: Socket?) = null
    }
}

/**
 * Starts [TlsTunnel] when the app process starts – before any Flutter engine
 * (UI, background sync, file picker) needs it. Not exported.
 */
class TlsTunnelInitProvider : ContentProvider() {
    override fun onCreate(): Boolean {
        runCatching { TlsTunnel.start(context!!) }
            .onFailure { Log.w("TlsTunnel", "Not started: ${it.javaClass.simpleName}") }
        return true
    }

    override fun query(uri: Uri, p: Array<out String>?, s: String?, a: Array<out String>?, o: String?): Cursor? = null
    override fun getType(uri: Uri): String? = null
    override fun insert(uri: Uri, values: ContentValues?): Uri? = null
    override fun delete(uri: Uri, s: String?, a: Array<out String>?): Int = 0
    override fun update(uri: Uri, v: ContentValues?, s: String?, a: Array<out String>?): Int = 0
}
