package io.github.ngxmobile

import android.os.Build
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
 */
class MainActivity : FlutterFragmentActivity() {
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
    }
}
