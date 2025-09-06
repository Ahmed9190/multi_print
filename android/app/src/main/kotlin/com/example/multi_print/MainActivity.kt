package com.example.multi_print

import android.content.Intent
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.example.multi_print.sharing.ShareReceiver

class MainActivity : FlutterActivity() {
    private val CHANNEL = "restaurant_printer/platform"
    private var methodChannel: MethodChannel? = null
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Create method channel
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        
        // Set up share intent handling
        handleShareIntent(intent)
    }
    
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleShareIntent(intent)
    }
    
    private fun handleShareIntent(intent: Intent?) {
        if (intent == null) return
        
        Log.d("MainActivity", "Handling share intent: ${intent.action}")
        
        when (intent.action) {
            Intent.ACTION_SEND,
            Intent.ACTION_SEND_MULTIPLE -> {
                // Forward to share receiver
                val shareReceiver = ShareReceiver(methodChannel!!)
                shareReceiver.onReceive(this, intent)
            }
        }
    }
}
