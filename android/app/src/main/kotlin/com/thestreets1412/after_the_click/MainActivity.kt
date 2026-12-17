package com.thestreets1412.after_the_click

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.os.StatFs
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "after_the_click/host")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "prepareStorage" -> {
                            // CameraX may leave an unprocessed JPEG if the process dies.
                            // Only inspect its own filename pattern before starting the camera.
                            val capture = Regex("""CAP-?[0-9]+\.jpg""")
                            val stale = cacheDir.listFiles { f ->
                                f.isFile && capture.matches(f.name)
                            } ?: error("Cache unavailable")
                            check(stale.all { it.delete() })
                            result.success(File(noBackupFilesDir, "lab").absolutePath)
                        }
                        "availableBytes" -> result.success(StatFs(noBackupFilesDir.path).availableBytes)
                        "openSettings" -> {
                            startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                                Uri.fromParts("package", packageName, null)))
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (_: Exception) {
                    result.error("host_unavailable", "Android service unavailable", null)
                }
            }
    }
}
