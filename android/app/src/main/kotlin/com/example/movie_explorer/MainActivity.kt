package com.example.movie_explorer

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val firebaseConfigChannel = "movie_explorer/firebase_config"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, firebaseConfigChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "defaultWebClientId" -> result.success(defaultWebClientId())
                    else -> result.notImplemented()
                }
            }
    }

    private fun defaultWebClientId(): String? {
        val resourceId = resources.getIdentifier(
            "default_web_client_id",
            "string",
            packageName
        )

        if (resourceId == 0) {
            return null
        }

        return getString(resourceId).takeIf { it.isNotBlank() }
    }
}
