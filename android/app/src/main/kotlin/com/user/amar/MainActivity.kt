package com.sizh.rideon.rider.taxiapp

import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.rideon/mapbox"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getMapboxAccessToken") {
                try {
                    val appInfo = packageManager.getApplicationInfo(packageName, PackageManager.GET_META_DATA)
                    val token = appInfo.metaData?.getString("com.mapbox.token") ?: ""
                    result.success(token)
                } catch (e: Exception) {
                    result.error("ERROR", "Failed to get Mapbox token", e.message)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
