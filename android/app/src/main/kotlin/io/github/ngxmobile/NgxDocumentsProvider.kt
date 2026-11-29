package io.github.ngxmobile

import android.app.AuthenticationRequiredException
import android.app.PendingIntent
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.res.AssetFileDescriptor
import android.database.Cursor
import android.database.MatrixCursor
import android.graphics.Point
import android.os.Build
import android.os.Bundle
import android.os.CancellationSignal
import android.os.ParcelFileDescriptor
import android.os.SystemClock
import android.provider.DocumentsContract
import android.provider.DocumentsContract.Document
import android.provider.DocumentsContract.Root
import android.provider.DocumentsProvider
import org.json.JSONObject
import java.io.File
import java.io.FileNotFoundException

/**
 * "Show in file picker": lists the documents of every server profile in the
 * system file picker (Storage Access Framework), so other apps can attach or
 * upload them directly – without saving a copy first.
 *
 * All data comes from the Dart side through [ProviderEngine]. Files are
 * read-only. When the app lock is enabled, documents are only served shortly
 * after the app was unlocked; otherwise the picker shows an "unlock" action
 * that opens the app.
 */
class NgxDocumentsProvider : DocumentsProvider() {
    companion object {
        fun authority(context: Context) = "${context.packageName}.documents"

        private const val PREFS = "documents_provider"
        private const val KEY_CONFIG = "config"

        /**
         * Stores the roots and lock settings computed by the app (JSON, see
         * `filePickerConfig` in Dart) and enables or disables the provider
         * component. Root queries are answered from this cache so the system
         * file picker never waits for a Flutter engine.
         */
        fun configure(context: Context, enabled: Boolean, config: String?) {
            if (config != null) {
                context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(KEY_CONFIG, config).apply()
            }
            setEnabled(context, enabled)
        }

        /** Enables or disables the provider component (setting in the app). */
        private fun setEnabled(context: Context, enabled: Boolean) {
            val component = ComponentName(context, NgxDocumentsProvider::class.java)
            val state = if (enabled) {
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED
            } else {
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED
            }
            if (context.packageManager.getComponentEnabledSetting(component) != state) {
                context.packageManager.setComponentEnabledSetting(component, state, PackageManager.DONT_KILL_APP)
            }
            notifyChanged(context)
        }

        fun notifyChanged(context: Context) {
            val authority = authority(context)
            context.contentResolver.notifyChange(DocumentsContract.buildRootsUri(authority), null)
        }

        private val ROOT_COLUMNS = arrayOf(
            Root.COLUMN_ROOT_ID, Root.COLUMN_TITLE, Root.COLUMN_SUMMARY, Root.COLUMN_FLAGS,
            Root.COLUMN_ICON, Root.COLUMN_DOCUMENT_ID,
        )
        private val DOCUMENT_COLUMNS = arrayOf(
            Document.COLUMN_DOCUMENT_ID, Document.COLUMN_DISPLAY_NAME, Document.COLUMN_MIME_TYPE,
            Document.COLUMN_LAST_MODIFIED, Document.COLUMN_SIZE, Document.COLUMN_FLAGS, Document.COLUMN_SUMMARY,
        )
    }

    /** Lock state reported by the running app (see MainActivity). */
    object LockState {
        @Volatile var locked: Boolean = true
        @Volatile var lastUnlockedAt: Long = 0L

        fun report(locked: Boolean) {
            this.locked = locked
            if (!locked) lastUnlockedAt = SystemClock.elapsedRealtime()
        }

        /** After unlocking, the picker may be used for the lock timeout, but at least five minutes. */
        fun allows(lockEnabled: Boolean, timeoutSeconds: Int): Boolean {
            if (!lockEnabled) return true
            if (locked || lastUnlockedAt == 0L) return false
            val grace = maxOf(timeoutSeconds, 300) * 1000L
            return SystemClock.elapsedRealtime() - lastUnlockedAt < grace
        }
    }

    private class RootsInfo(
        val enabled: Boolean,
        val lockEnabled: Boolean,
        val lockTimeout: Int,
        val lockedMessage: String,
        val roots: List<Map<*, *>>,
    )

    override fun onCreate(): Boolean = true

    private val ctx: Context get() = context!!

    private fun engine(method: String, args: Map<String, Any?> = emptyMap(), timeout: Long = 30): Any? =
        ProviderEngine.call(ctx, method, args, timeout)

    /** Cached configuration from the app; empty until the app ran once. */
    private fun rootsInfo(): RootsInfo {
        val raw = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY_CONFIG, null)
        val json = raw?.let { runCatching { JSONObject(it) }.getOrNull() } ?: JSONObject()
        val roots = json.optJSONArray("roots")
        return RootsInfo(
            enabled = json.optBoolean("enabled", true),
            // Unknown lock state (app never configured the provider) → treat as locked.
            lockEnabled = json.optBoolean("lockEnabled", raw == null),
            lockTimeout = json.optInt("lockTimeoutSeconds", 0),
            lockedMessage = json.optString("lockedMessage", ""),
            roots = (0 until (roots?.length() ?: 0)).mapNotNull { i ->
                roots?.optJSONObject(i)?.let { o ->
                    mapOf("id" to o.optString("id"), "title" to o.optString("title"), "summary" to o.optString("summary"))
                }
            },
        )
    }

    /** Throws (or flags the cursor) when the app lock forbids access. */
    private fun checkUnlocked(cursor: MatrixCursor? = null): Boolean {
        val info = rootsInfo()
        if (!info.enabled) throw FileNotFoundException("disabled")
        if (LockState.allows(info.lockEnabled, info.lockTimeout)) return true
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val launch = ctx.packageManager.getLaunchIntentForPackage(ctx.packageName)
                ?: Intent(ctx, MainActivity::class.java)
            launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            val pending = PendingIntent.getActivity(ctx, 0, launch, PendingIntent.FLAG_IMMUTABLE)
            throw AuthenticationRequiredException(SecurityException(info.lockedMessage), pending)
        }
        cursor?.extras = Bundle().apply { putString(DocumentsContract.EXTRA_ERROR, info.lockedMessage) }
        return false
    }

    override fun queryRoots(projection: Array<out String>?): Cursor {
        val cursor = MatrixCursor(projection ?: ROOT_COLUMNS)
        val info = rootsInfo()
        if (!info.enabled) return cursor
        for (root in info.roots) {
            val id = root["id"] as? String ?: continue
            cursor.newRow().apply {
                add(Root.COLUMN_ROOT_ID, id)
                add(Root.COLUMN_DOCUMENT_ID, id)
                add(Root.COLUMN_TITLE, root["title"] as? String ?: "ngxMobile")
                add(Root.COLUMN_SUMMARY, root["summary"] as? String)
                add(Root.COLUMN_ICON, R.mipmap.ic_launcher)
                add(Root.COLUMN_FLAGS, Root.FLAG_SUPPORTS_SEARCH or Root.FLAG_SUPPORTS_RECENTS)
            }
        }
        cursor.setNotificationUri(ctx.contentResolver, DocumentsContract.buildRootsUri(authority(ctx)))
        return cursor
    }

    private fun addRow(cursor: MatrixCursor, row: Map<*, *>) {
        val dir = row["dir"] as? Boolean ?: false
        cursor.newRow().apply {
            add(Document.COLUMN_DOCUMENT_ID, row["id"] as? String)
            add(Document.COLUMN_DISPLAY_NAME, row["name"] as? String)
            add(Document.COLUMN_MIME_TYPE, if (dir) Document.MIME_TYPE_DIR else row["mime"] as? String)
            add(Document.COLUMN_LAST_MODIFIED, (row["modified"] as? Number)?.toLong())
            add(Document.COLUMN_SIZE, (row["size"] as? Number)?.toLong())
            add(Document.COLUMN_SUMMARY, row["summary"] as? String)
            add(Document.COLUMN_FLAGS, if (!dir && row["thumbnail"] == true) Document.FLAG_SUPPORTS_THUMBNAIL else 0)
        }
    }

    private fun rows(result: Any?): List<Map<*, *>> = (result as? List<*>)?.filterIsInstance<Map<*, *>>().orEmpty()

    override fun queryDocument(documentId: String, projection: Array<out String>?): Cursor {
        val cursor = MatrixCursor(projection ?: DOCUMENT_COLUMNS)
        val row = engine("document", mapOf("documentId" to documentId)) as? Map<*, *>
            ?: throw FileNotFoundException(documentId)
        addRow(cursor, row)
        return cursor
    }

    override fun queryChildDocuments(parentId: String, projection: Array<out String>?, sortOrder: String?): Cursor {
        val cursor = MatrixCursor(projection ?: DOCUMENT_COLUMNS)
        if (!checkUnlocked(cursor)) return cursor
        rows(engine("children", mapOf("documentId" to parentId), timeout = 60)).forEach { addRow(cursor, it) }
        cursor.setNotificationUri(
            ctx.contentResolver,
            DocumentsContract.buildChildDocumentsUri(authority(ctx), parentId),
        )
        return cursor
    }

    override fun querySearchDocuments(rootId: String, query: String, projection: Array<out String>?): Cursor {
        val cursor = MatrixCursor(projection ?: DOCUMENT_COLUMNS)
        if (!checkUnlocked(cursor)) return cursor
        rows(engine("search", mapOf("profileId" to rootId, "query" to query), timeout = 60)).forEach { addRow(cursor, it) }
        return cursor
    }

    override fun queryRecentDocuments(rootId: String, projection: Array<out String>?): Cursor {
        val cursor = MatrixCursor(projection ?: DOCUMENT_COLUMNS)
        if (!checkUnlocked(cursor)) return cursor
        rows(engine("recent", mapOf("profileId" to rootId))).forEach { addRow(cursor, it) }
        return cursor
    }

    override fun openDocument(documentId: String, mode: String, signal: CancellationSignal?): ParcelFileDescriptor {
        if (mode.contains('w') || mode.contains('t') || mode.contains('a')) {
            throw FileNotFoundException("Documents are read-only")
        }
        checkUnlocked()
        val result = engine("open", mapOf("documentId" to documentId), timeout = 300) as? Map<*, *>
        val path = result?.get("path") as? String ?: throw FileNotFoundException(documentId)
        return ParcelFileDescriptor.open(File(path), ParcelFileDescriptor.MODE_READ_ONLY)
    }

    override fun openDocumentThumbnail(
        documentId: String,
        sizeHint: Point?,
        signal: CancellationSignal?,
    ): AssetFileDescriptor {
        checkUnlocked()
        val result = engine("thumbnail", mapOf("documentId" to documentId)) as? Map<*, *>
        val path = result?.get("path") as? String ?: throw FileNotFoundException(documentId)
        val pfd = ParcelFileDescriptor.open(File(path), ParcelFileDescriptor.MODE_READ_ONLY)
        return AssetFileDescriptor(pfd, 0, AssetFileDescriptor.UNKNOWN_LENGTH)
    }
}
