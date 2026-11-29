package io.github.ngxmobile

import android.content.Intent
import android.os.Build
import android.security.KeyChain
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * FlutterFragmentActivity is required by local_auth (BiometricPrompt).
 *
 * The "security" channel lets the app
 *  - set FLAG_SECURE (blocks screenshots / screen recording, opt-in) and
 *  - hide the recent-apps thumbnail on Android 13+ without blocking screenshots.
 *
 * The "platform" channel
 *  - starts the native single sign-on for servers with client certificates
 *    ([SsoActivity]) and
 *  - configures the file-picker integration ([NgxDocumentsProvider]).
 */
class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val SSO_REQUEST = 4711
        private const val INSTALL_REQUEST = 4712
    }

    private var ssoResult: MethodChannel.Result? = null
    private var installResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "io.github.ngxmobile/security")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "configure" -> {
                        val secure = call.argument<Boolean>("secure") ?: false
                        val hideRecents = call.argument<Boolean>("hideRecents") ?: false
                        runOnUiThread {
                            if (secure) {
                                window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                            } else {
                                window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                            }
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                                setRecentsScreenshotEnabled(!hideRecents)
                            }
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "io.github.ngxmobile/platform")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "ssoLogin" -> {
                        val baseUrl = call.argument<String>("baseUrl")
                        val loginPath = call.argument<String>("loginPath")
                        if (baseUrl == null || loginPath == null) {
                            result.error("args", "baseUrl and loginPath required", null)
                            return@setMethodCallHandler
                        }
                        ssoResult?.success(null)
                        ssoResult = result
                        SsoActivity.pending = SsoActivity.Request(
                            baseUrl,
                            loginPath,
                            TlsMaterial.fromMap(call.argument<Map<*, *>>("tls")),
                        )
                        @Suppress("DEPRECATION")
                        startActivityForResult(Intent(this, SsoActivity::class.java), SSO_REQUEST)
                    }
                    "filePicker.configure" -> {
                        NgxDocumentsProvider.configure(
                            this,
                            call.argument<Boolean>("enabled") ?: true,
                            call.argument<String>("config"),
                        )
                        result.success(null)
                    }
                    "keychain.choose" -> {
                        // System dialog listing the certificates installed in Android
                        // (Settings → Security → Encryption & credentials).
                        val host = call.argument<String>("host")
                        val port = call.argument<Int>("port") ?: -1
                        KeyChain.choosePrivateKeyAlias(
                            this,
                            { alias -> runOnUiThread { result.success(alias) } },
                            null,
                            null,
                            host,
                            port,
                            call.argument<String>("alias"),
                        )
                        TlsTunnel.clearKeys()
                    }
                    "keychain.install" -> {
                        // Android's own installer (asks for the file password and a
                        // name). Without bytes it lets the user pick the file.
                        val intent = KeyChain.createInstallIntent()
                        call.argument<ByteArray>("pkcs12")?.let { intent.putExtra(KeyChain.EXTRA_PKCS12, it) }
                        call.argument<String>("name")?.let { intent.putExtra(KeyChain.EXTRA_NAME, it) }
                        installResult?.success(false)
                        installResult = result
                        try {
                            @Suppress("DEPRECATION")
                            startActivityForResult(intent, INSTALL_REQUEST)
                        } catch (e: Exception) {
                            installResult = null
                            result.error("install", e.message, null)
                        }
                    }
                    "filePicker.lockState" -> {
                        NgxDocumentsProvider.LockState.report(call.argument<Boolean>("locked") ?: true)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == INSTALL_REQUEST) {
            installResult?.success(resultCode == RESULT_OK)
            installResult = null
        }
        if (requestCode == SSO_REQUEST) {
            SsoActivity.pending = null
            ssoResult?.success(data?.getStringExtra(SsoActivity.EXTRA_RESULT))
            ssoResult = null
        }
    }
}
