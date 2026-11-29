package io.github.ngxmobile

import android.annotation.SuppressLint
import android.app.Activity
import android.content.Intent
import android.graphics.Bitmap
import android.net.Uri
import android.net.http.SslError
import android.os.Bundle
import android.view.View
import android.view.ViewGroup
import android.webkit.ClientCertRequest
import android.webkit.CookieManager
import android.webkit.JavascriptInterface
import android.webkit.SslErrorHandler
import android.webkit.WebChromeClient
import android.webkit.WebResourceError
import android.webkit.WebResourceRequest
import android.webkit.WebStorage
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.FrameLayout
import android.widget.ProgressBar
import org.json.JSONObject

/**
 * Single sign-on for servers that need a client certificate (mutual TLS) or
 * an own CA: the Flutter WebView plugin always declines client-certificate
 * requests, so this activity hosts a plain Android WebView that answers them
 * with the profile's certificate.
 *
 * The flow mirrors `lib/features/onboarding/sso_login_page.dart`: submit the
 * provider's form on the server's login page, wait until the identity
 * provider redirects back, then read the API token on the server's origin
 * and hand it back. Cookies and web storage are wiped before and after.
 *
 * The TLS material is passed through [pending] (memory only) instead of the
 * intent, so no private key ends up in saved activity state.
 */
class SsoActivity : Activity() {
    class Request(val baseUrl: String, val loginPath: String, val tls: TlsMaterial?)

    companion object {
        const val EXTRA_RESULT = "result"

        @Volatile
        var pending: Request? = null
    }

    private lateinit var request: Request
    private lateinit var webView: WebView
    private lateinit var progress: ProgressBar
    private lateinit var base: Uri
    private var submitted = false
    private var fetching = false
    private var done = false

    @SuppressLint("SetJavaScriptEnabled")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val req = pending
        if (req == null) {
            finishWith(JSONObject().put("error", "cancelled").toString(), RESULT_CANCELED)
            return
        }
        request = req
        base = Uri.parse(req.baseUrl)
        title = base.host

        val root = FrameLayout(this)
        webView = WebView(this)
        progress = ProgressBar(this, null, android.R.attr.progressBarStyleHorizontal).apply {
            isIndeterminate = false
            max = 100
        }
        root.addView(webView, FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT))
        root.addView(progress, FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 8))
        // Keep the page clear of the navigation bar (edge-to-edge on Android 15+).
        root.setOnApplyWindowInsetsListener { v, insets ->
            @Suppress("DEPRECATION")
            v.setPadding(0, 0, 0, insets.systemWindowInsetBottom)
            insets
        }
        setContentView(root)

        with(webView.settings) {
            javaScriptEnabled = true
            domStorageEnabled = true
            allowFileAccess = false
            allowContentAccess = false
        }
        webView.addJavascriptInterface(Bridge(), "NgxSso")
        webView.webChromeClient = object : WebChromeClient() {
            override fun onProgressChanged(view: WebView, newProgress: Int) {
                progress.progress = newProgress
                progress.visibility = if (newProgress in 1..99) View.VISIBLE else View.GONE
            }
        }
        webView.webViewClient = Client()
        wipe {
            webView.loadUrl("${req.baseUrl}/accounts/login/")
        }
    }

    private fun wipe(then: () -> Unit) {
        WebStorage.getInstance().deleteAllData()
        if (::webView.isInitialized) webView.clearCache(true)
        CookieManager.getInstance().removeAllCookies { then() }
    }

    private fun sameOrigin(uri: Uri): Boolean =
        uri.host == base.host && uri.port == base.port && uri.scheme == base.scheme

    private val rootPath: String get() = (base.path ?: "").trimEnd('/')

    private fun finishWith(message: String, code: Int = RESULT_OK) {
        if (done) return
        done = true
        setResult(code, Intent().putExtra(EXTRA_RESULT, message))
        if (::webView.isInitialized) {
            wipe { finish() }
        } else {
            finish()
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        if (::webView.isInitialized && webView.canGoBack()) {
            webView.goBack()
        } else {
            finishWith(JSONObject().put("error", "cancelled").toString(), RESULT_CANCELED)
        }
    }

    override fun onDestroy() {
        if (::webView.isInitialized) {
            webView.stopLoading()
            webView.destroy()
        }
        super.onDestroy()
    }

    private inner class Bridge {
        @JavascriptInterface
        fun postMessage(message: String) {
            runOnUiThread { finishWith(message) }
        }
    }

    private inner class Client : WebViewClient() {
        override fun onPageStarted(view: WebView, url: String?, favicon: Bitmap?) {
            url?.let { title = Uri.parse(it).host }
        }

        override fun onPageFinished(view: WebView, url: String?) {
            if (done || url == null) return
            val uri = Uri.parse(url)
            if (!sameOrigin(uri)) return
            // System CAs switched off: the server's certificate must be pinned
            // or issued by the own CA, even if Android trusts it.
            val tls = request.tls
            if (uri.scheme == "https" && tls != null && !tls.trustSystem) {
                val cert = TlsMaterial.x509Of(view.certificate)
                if (cert == null || !tls.accepts(cert)) {
                    finishWith(JSONObject().put("error", "certificate").toString(), RESULT_CANCELED)
                    return
                }
            }
            val path = (uri.path ?: "").removePrefix(rootPath)
            if (path.startsWith("/accounts/login") && !submitted) {
                submitted = true
                val selector = JSONObject.quote("form[action*=\"${request.loginPath}\"]")
                view.evaluateJavascript(
                    "var f=document.querySelector($selector);" +
                        "if(f){f.submit();}else{NgxSso.postMessage(JSON.stringify({error:'provider_form_missing'}));}",
                    null,
                )
            } else if (!path.startsWith("/accounts/") && !fetching) {
                fetching = true
                view.evaluateJavascript(tokenScript(), null)
            }
        }

        override fun onReceivedError(view: WebView, req: WebResourceRequest, error: WebResourceError) {
            if (req.isForMainFrame) {
                finishWith(JSONObject().put("error", "load_${error.errorCode}").toString(), RESULT_CANCELED)
            }
        }

        override fun onReceivedClientCertRequest(view: WebView, req: ClientCertRequest) {
            val tls = request.tls ?: return req.cancel()
            // KeyChain access blocks – never on the UI thread.
            Thread {
                val material = runCatching { tls.keyMaterial(applicationContext) }.getOrNull()
                if (material == null) req.cancel() else req.proceed(material.first, material.second)
            }.start()
        }

        @SuppressLint("WebViewClientOnReceivedSslError")
        override fun onReceivedSslError(view: WebView, handler: SslErrorHandler, error: SslError) {
            val certificate = TlsMaterial.x509Of(error.certificate)
            if (certificate != null && request.tls?.accepts(certificate) == true) {
                handler.proceed()
            } else {
                handler.cancel()
                finishWith(JSONObject().put("error", "certificate").toString(), RESULT_CANCELED)
            }
        }
    }

    private fun tokenScript(): String {
        val profile = JSONObject.quote("${request.baseUrl}/api/profile/")
        val generate = JSONObject.quote("${request.baseUrl}/api/profile/generate_auth_token/")
        return """
(async function () {
  const send = (o) => NgxSso.postMessage(JSON.stringify(o));
  try {
    const headers = {'Accept': 'application/json'};
    let r = await fetch($profile, {credentials: 'same-origin', headers});
    if (!r.ok) { send({error: 'profile_' + r.status}); return; }
    let p = await r.json();
    let t = p.auth_token;
    if (!t) {
      const c = (document.cookie.match(/(?:^|; )csrftoken=([^;]+)/) || [])[1] || '';
      r = await fetch($generate, {method: 'POST', credentials: 'same-origin',
        headers: Object.assign({'X-CSRFToken': c}, headers)});
      if (r.ok) { p = await r.json(); t = (typeof p === 'string') ? p : (p.token || p.auth_token); }
    }
    send(t ? {token: t} : {error: 'no_token'});
  } catch (e) { send({error: 'script'}); }
})();
"""
    }
}
