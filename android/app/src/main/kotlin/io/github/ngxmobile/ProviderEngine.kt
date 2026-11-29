package io.github.ngxmobile

import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import java.io.FileNotFoundException
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

/**
 * Headless Flutter engine that answers the documents provider's calls
 * (`lib/services/documents_provider_host.dart`). Started on first use and shut
 * down after a few idle minutes to give the memory back.
 *
 * Provider calls arrive on binder threads; method channel calls must be made
 * on the main thread, so every call is posted there and the binder thread
 * waits for the answer.
 */
object ProviderEngine {
    private const val CHANNEL = "io.github.ngxmobile/documents_provider_engine"
    /** Top-level function in lib/main.dart. */
    private const val ENTRYPOINT = "documentsProvider"
    private const val IDLE_SHUTDOWN_MS = 3 * 60 * 1000L

    private val main = Handler(Looper.getMainLooper())
    private var engine: FlutterEngine? = null
    private var channel: MethodChannel? = null
    private var ready = CountDownLatch(1)
    private val shutdown = Runnable { destroy() }

    /** Calls [method] in Dart and returns its result (blocking). */
    fun call(context: Context, method: String, args: Map<String, Any?>, timeoutSeconds: Long = 30): Any? {
        check(Looper.myLooper() != Looper.getMainLooper()) { "ProviderEngine.call on the main thread" }
        val readyLatch = start(context.applicationContext)
        if (!readyLatch.await(20, TimeUnit.SECONDS)) throw FileNotFoundException("ngxMobile engine did not start")

        val done = CountDownLatch(1)
        var value: Any? = null
        var failure: String? = null
        main.post {
            main.removeCallbacks(shutdown)
            val ch = channel
            if (ch == null) {
                failure = "engine stopped"
                done.countDown()
                return@post
            }
            ch.invokeMethod(method, args, object : MethodChannel.Result {
                override fun success(result: Any?) {
                    value = result
                    done.countDown()
                }

                override fun error(code: String, message: String?, details: Any?) {
                    failure = "$code: ${message ?: ""}"
                    done.countDown()
                }

                override fun notImplemented() {
                    failure = "not implemented: $method"
                    done.countDown()
                }
            })
            main.postDelayed(shutdown, IDLE_SHUTDOWN_MS)
        }
        if (!done.await(timeoutSeconds, TimeUnit.SECONDS)) throw FileNotFoundException("Timeout ($method)")
        failure?.let { throw FileNotFoundException(it) }
        return value
    }

    /** Starts the engine if needed; returns the latch that opens once Dart is ready. */
    private fun start(context: Context): CountDownLatch {
        val started = CountDownLatch(1)
        var latch: CountDownLatch = ready
        main.post {
            if (engine == null) {
                ready = CountDownLatch(1)
                val readyLatch = ready
                val loader = FlutterInjector.instance().flutterLoader()
                loader.startInitialization(context)
                loader.ensureInitializationComplete(context, null)
                val e = FlutterEngine(context)
                val ch = MethodChannel(e.dartExecutor.binaryMessenger, CHANNEL)
                ch.setMethodCallHandler { call, result ->
                    if (call.method == "ready") {
                        readyLatch.countDown()
                        result.success(null)
                    } else {
                        result.notImplemented()
                    }
                }
                e.dartExecutor.executeDartEntrypoint(
                    DartExecutor.DartEntrypoint(loader.findAppBundlePath(), ENTRYPOINT),
                )
                engine = e
                channel = ch
                main.postDelayed(shutdown, IDLE_SHUTDOWN_MS)
            }
            latch = ready
            started.countDown()
        }
        started.await(30, TimeUnit.SECONDS)
        return latch
    }

    private fun destroy() {
        engine?.destroy()
        engine = null
        channel = null
    }
}
