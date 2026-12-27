package tech.hammerhead.hopline

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Environment
import android.provider.DocumentsContract
import android.webkit.MimeTypeMap
import androidx.core.content.FileProvider
import java.io.File

private const val STORAGE_AUTHORITY = "com.android.externalstorage.documents"
private const val ANY_TYPE = "*/*"

fun Activity.openFile(path: String): Boolean {
    val file = File(path)
    if (!file.exists()) return false
    val extension = file.extension.lowercase()
    val type = MimeTypeMap.getSingleton().getMimeTypeFromExtension(extension)
    val uri = FileProvider.getUriForFile(this, "$packageName.files", file)
    return view(uri, type ?: ANY_TYPE)
}

fun Activity.openFolderOf(path: String): Boolean {
    val folder = File(path).parentFile ?: return false
    val shared = Environment.getExternalStorageDirectory()
    if (!folder.startsWith(shared)) return false
    val document = DocumentsContract.buildDocumentUri(
        STORAGE_AUTHORITY,
        "primary:${folder.relativeTo(shared).path}",
    )
    return view(document, DocumentsContract.Document.MIME_TYPE_DIR)
}

private fun Activity.view(uri: Uri, type: String): Boolean {
    val intent = Intent(Intent.ACTION_VIEW)
        .setDataAndType(uri, type)
        .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
    return try {
        startActivity(intent)
        true
    } catch (_: ActivityNotFoundException) {
        false
    } catch (_: SecurityException) {
        false
    }
}
