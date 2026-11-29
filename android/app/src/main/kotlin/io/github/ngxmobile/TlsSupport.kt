package io.github.ngxmobile

import android.net.http.SslCertificate
import android.os.Build
import android.util.Base64
import java.io.ByteArrayInputStream
import java.security.KeyFactory
import java.security.KeyStore
import java.security.MessageDigest
import java.security.PrivateKey
import java.security.cert.CertificateFactory
import java.security.cert.X509Certificate
import java.security.spec.PKCS8EncodedKeySpec

/**
 * TLS settings of a server profile as handed over from Dart (see
 * `lib/domain/models/tls_config.dart`). Kept in memory only.
 */
class TlsMaterial(
    val clientCertificate: ByteArray?,
    val clientCertificatePassword: String?,
    val caCertificate: ByteArray?,
    val trustedFingerprints: List<String>,
    /** Client certificate from the Android credential store (KeyChain alias). */
    val keyChainAlias: String? = null,
    /** Whether certificates trusted by Android are accepted (off = only own CA and pinned ones). */
    val trustSystem: Boolean = true,
) {
    /**
     * Private key and certificate chain of the client certificate – from the
     * imported file or the Android credential store. Blocking (KeyChain);
     * never call on the main thread.
     */
    fun keyMaterial(context: android.content.Context): Pair<PrivateKey, Array<X509Certificate>>? {
        val alias = keyChainAlias ?: return fileKeyMaterial
        val key = android.security.KeyChain.getPrivateKey(context, alias) ?: return null
        val chain = android.security.KeyChain.getCertificateChain(context, alias) ?: return null
        return key to chain
    }

    private val fileKeyMaterial: Pair<PrivateKey, Array<X509Certificate>>? by lazy { loadKeyMaterial() }

    private val ca: X509Certificate? by lazy {
        caCertificate?.let { runCatching { parseCertificates(it).firstOrNull() }.getOrNull() }
    }

    /**
     * Whether a server certificate that failed the WebView's validation is
     * acceptable: its fingerprint was explicitly trusted, or it was issued by
     * the configured CA.
     */
    fun accepts(certificate: X509Certificate): Boolean {
        if (trustedFingerprints.contains(fingerprint(certificate.encoded))) return true
        val authority = ca ?: return false
        return runCatching {
            certificate.checkValidity()
            certificate.verify(authority.publicKey)
            true
        }.getOrDefault(false)
    }

    private fun loadKeyMaterial(): Pair<PrivateKey, Array<X509Certificate>>? {
        val bytes = clientCertificate ?: return null
        val password = clientCertificatePassword?.toCharArray() ?: CharArray(0)
        // PKCS#12 (.p12/.pfx)
        runCatching {
            val store = KeyStore.getInstance("PKCS12")
            store.load(ByteArrayInputStream(bytes), password)
            for (alias in store.aliases()) {
                if (!store.isKeyEntry(alias)) continue
                val key = store.getKey(alias, password) as? PrivateKey ?: continue
                val chain = store.getCertificateChain(alias)?.filterIsInstance<X509Certificate>() ?: continue
                if (chain.isNotEmpty()) return key to chain.toTypedArray()
            }
        }
        // PEM bundle with an unencrypted PKCS#8 key ("BEGIN PRIVATE KEY").
        return runCatching {
            val text = String(bytes, Charsets.US_ASCII)
            val keyBase64 = Regex(
                "-----BEGIN PRIVATE KEY-----(.+?)-----END PRIVATE KEY-----",
                RegexOption.DOT_MATCHES_ALL,
            ).find(text)?.groupValues?.get(1) ?: return null
            val der = Base64.decode(keyBase64.replace(Regex("\\s"), ""), Base64.DEFAULT)
            val spec = PKCS8EncodedKeySpec(der)
            val key = listOf("RSA", "EC").firstNotNullOfOrNull { algorithm ->
                runCatching { KeyFactory.getInstance(algorithm).generatePrivate(spec) }.getOrNull()
            } ?: return null
            val chain = parseCertificates(bytes)
            if (chain.isEmpty()) null else key to chain.toTypedArray()
        }.getOrNull()
    }

    companion object {
        fun fromMap(map: Map<*, *>?): TlsMaterial? {
            if (map == null) return null
            @Suppress("UNCHECKED_CAST")
            return TlsMaterial(
                clientCertificate = map["clientCertificate"] as? ByteArray,
                clientCertificatePassword = map["clientCertificatePassword"] as? String,
                caCertificate = map["caCertificate"] as? ByteArray,
                trustedFingerprints = (map["trustedFingerprints"] as? List<String>).orEmpty(),
                keyChainAlias = map["keyChainAlias"] as? String,
                trustSystem = map["trustSystem"] as? Boolean ?: true,
            )
        }

        /** SHA-256 in the same notation as Dart's `sha256Fingerprint`. */
        fun fingerprint(der: ByteArray): String =
            MessageDigest.getInstance("SHA-256").digest(der).joinToString(":") { "%02X".format(it) }

        fun parseCertificates(bytes: ByteArray): List<X509Certificate> {
            val factory = CertificateFactory.getInstance("X.509")
            return factory.generateCertificates(ByteArrayInputStream(bytes)).filterIsInstance<X509Certificate>()
        }

        /** The X.509 certificate behind a WebView [SslCertificate]. */
        fun x509Of(certificate: SslCertificate?): X509Certificate? {
            if (certificate == null) return null
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) return certificate.x509Certificate
            // Before Android 10 the encoded certificate is only exposed through
            // the saved state bundle.
            val bytes = SslCertificate.saveState(certificate)?.getByteArray("x509-certificate") ?: return null
            return runCatching { parseCertificates(bytes).firstOrNull() }.getOrNull()
        }
    }
}
