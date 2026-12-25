package com.example.quick_rewise

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.Intent
import android.net.Uri
import android.provider.OpenableColumns
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

/** Sharing and opening files for lib/platform.dart. */
class MainActivity : FlutterActivity() {
    private val openRequest = 41
    private val saveRequest = 42
    private val maxFileBytes = 2 * 1024 * 1024

    private var waiting: MethodChannel.Result? = null
    private var textToSave = ""

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "revisex/phone").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "shareImage" -> shareImage(call, result)
                    "openText" -> ask(result, openRequest, Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "*/*"
                        putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("text/*", "application/csv"))
                    })
                    "saveText" -> {
                        textToSave = call.argument<String>("text")!!
                        ask(result, saveRequest, Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "text/csv"
                            putExtra(Intent.EXTRA_TITLE, call.argument<String>("name"))
                        })
                    }
                    else -> result.notImplemented()
                }
            } catch (e: ActivityNotFoundException) {
                waiting = null
                result.error("no_app", "No app on this phone can do that.", null)
            } catch (e: Exception) {
                waiting = null
                result.error("failed", e.message, null)
            }
        }
    }

    private fun shareImage(call: MethodCall, result: MethodChannel.Result) {
        val folder = File(cacheDir, "shared").apply { mkdirs() }
        val file = File(folder, "revisex-result.png")
        file.writeBytes(call.argument<ByteArray>("png")!!)
        val uri = FileProvider.getUriForFile(this, "$packageName.files", file)
        val send = Intent(Intent.ACTION_SEND).apply {
            type = "image/png"
            putExtra(Intent.EXTRA_STREAM, uri)
            putExtra(Intent.EXTRA_TEXT, call.argument<String>("text"))
            clipData = ClipData.newRawUri(null, uri)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        startActivity(Intent.createChooser(send, null))
        result.success(null)
    }

    @Suppress("DEPRECATION")
    private fun ask(result: MethodChannel.Result, request: Int, intent: Intent) {
        if (waiting != null) {
            result.error("busy", "A file window is already open.", null)
            return
        }
        waiting = result
        startActivityForResult(intent, request)
    }

    @Deprecated("Needed because FlutterActivity is not a ComponentActivity")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != openRequest && requestCode != saveRequest) return
        val result = waiting ?: return
        waiting = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(if (requestCode == openRequest) null else false)
            return
        }
        // Files can live in the cloud, so never read them on the main thread.
        Thread {
            try {
                val answer: Any = if (requestCode == openRequest) read(uri) else {
                    contentResolver.openOutputStream(uri, "wt")!!.use { it.write(textToSave.toByteArray()) }
                    true
                }
                runOnUiThread { result.success(answer) }
            } catch (e: Exception) {
                runOnUiThread { result.error("failed", e.message ?: "The file could not be used.", null) }
            }
        }.start()
    }

    private fun read(uri: Uri): Map<String, String> {
        var name = "Notes"
        contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use {
            if (it.moveToFirst()) name = it.getString(0) ?: name
        }
        val bytes = contentResolver.openInputStream(uri)!!.use { input ->
            val out = java.io.ByteArrayOutputStream()
            val buffer = ByteArray(16384)
            while (true) {
                val n = input.read(buffer)
                if (n < 0) break
                out.write(buffer, 0, n)
                if (out.size() > maxFileBytes) throw Exception("That file is too big. The limit is 2 MB.")
            }
            out.toByteArray()
        }
        if (bytes.any { it == 0.toByte() }) throw Exception("That is not a plain text file.")
        return mapOf("name" to name.substringBeforeLast('.'), "text" to String(bytes, Charsets.UTF_8))
    }
}
