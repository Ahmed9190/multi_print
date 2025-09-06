package com.example.multi_print.sharing

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.util.Log
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class ShareReceiver(private val methodChannel: MethodChannel) : BroadcastReceiver() {
    companion object {
        private const val TAG = "ShareReceiver"
    }

    override fun onReceive(context: Context, intent: Intent) {
        try {
            Log.d(TAG, "Received share intent: ${intent.action}")
            
            when (intent.action) {
                Intent.ACTION_SEND -> {
                    handleSendIntent(context, intent)
                }
                Intent.ACTION_SEND_MULTIPLE -> {
                    handleSendMultipleIntent(context, intent)
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error handling share intent", e)
        }
    }

    private fun handleSendIntent(context: Context, intent: Intent) {
        try {
            val mimeType = intent.type ?: "*/*"
            val uri = intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM)
            
            if (uri != null) {
                Log.d(TAG, "Received single file: $uri with MIME type: $mimeType")
                val fileData = extractFileData(context, uri, mimeType)
                if (fileData != null) {
                    // Send to Flutter via method channel
                    methodChannel.invokeMethod("fileShared", fileData)
                }
            } else {
                // Handle text sharing
                val text = intent.getStringExtra(Intent.EXTRA_TEXT)
                if (text != null) {
                    Log.d(TAG, "Received text: $text")
                    val fileData = mapOf(
                        "fileName" to "shared_text.txt",
                        "filePath" to saveTextToFile(context, text),
                        "fileSize" to text.length.toLong(),
                        "mimeType" to "text/plain",
                        "sharedAt" to System.currentTimeMillis().toString()
                    )
                    methodChannel.invokeMethod("fileShared", fileData)
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error handling send intent", e)
        }
    }

    private fun handleSendMultipleIntent(context: Context, intent: Intent) {
        try {
            val uris = intent.getParcelableArrayListExtra<Uri>(Intent.EXTRA_STREAM)
            if (uris != null) {
                Log.d(TAG, "Received ${uris.size} files")
                // For simplicity, we'll just process the first file
                // In a real implementation, you might want to process all files
                if (uris.isNotEmpty()) {
                    val uri = uris[0]
                    val mimeType = intent.type ?: "*/*"
                    val fileData = extractFileData(context, uri, mimeType)
                    if (fileData != null) {
                        methodChannel.invokeMethod("fileShared", fileData)
                    }
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error handling send multiple intent", e)
        }
    }

    private fun extractFileData(context: Context, uri: Uri, mimeType: String): Map<String, Any>? {
        try {
            val contentResolver = context.contentResolver
            val inputStream = contentResolver.openInputStream(uri) ?: return null
            
            // Get file name from URI
            val fileName = getFileName(context, uri) ?: "shared_file"
            
            // Create temporary file
            val tempDir = File(context.cacheDir, "shared_files")
            if (!tempDir.exists()) {
                tempDir.mkdirs()
            }
            
            val tempFile = File(tempDir, fileName)
            val outputStream = FileOutputStream(tempFile)
            
            // Copy file data
            inputStream.copyTo(outputStream)
            inputStream.close()
            outputStream.close()
            
            // Return file data
            return mapOf(
                "fileName" to fileName,
                "filePath" to tempFile.absolutePath,
                "fileSize" to tempFile.length(),
                "mimeType" to mimeType,
                "sharedAt" to System.currentTimeMillis().toString()
            )
        } catch (e: Exception) {
            Log.e(TAG, "Error extracting file data", e)
            return null
        }
    }

    private fun getFileName(context: Context, uri: Uri): String? {
        try {
            // Query the content resolver for the file name
            val projection = arrayOf(android.provider.OpenableColumns.DISPLAY_NAME)
            context.contentResolver.query(uri, projection, null, null, null)?.use { cursor ->
                val displayNameColumn = cursor.getColumnIndexOrThrow(android.provider.OpenableColumns.DISPLAY_NAME)
                if (cursor.moveToFirst()) {
                    return cursor.getString(displayNameColumn)
                }
            }
            
            // Fallback to last path segment
            return uri.lastPathSegment
        } catch (e: Exception) {
            Log.e(TAG, "Error getting file name", e)
            return null
        }
    }

    private fun saveTextToFile(context: Context, text: String): String {
        try {
            val tempDir = File(context.cacheDir, "shared_texts")
            if (!tempDir.exists()) {
                tempDir.mkdirs()
            }
            
            val tempFile = File(tempDir, "shared_text_${System.currentTimeMillis()}.txt")
            val outputStream = FileOutputStream(tempFile)
            outputStream.write(text.toByteArray())
            outputStream.close()
            
            return tempFile.absolutePath
        } catch (e: Exception) {
            Log.e(TAG, "Error saving text to file", e)
            throw e
        }
    }
}