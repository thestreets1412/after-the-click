package com.thestreets1412.after_the_click

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.StatFs
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val reminders by lazy { LabReminders(applicationContext) }
    private val notificationRequest = 4125
    private var permissionReply: MethodChannel.Result? = null
    private var pendingRoll: String? = null
    private var tapsReady = false
    private lateinit var channel: MethodChannel

    override fun onCreate(savedInstanceState: Bundle?) {
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        if (savedInstanceState == null) pendingRoll = intent.reminderRoll()
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val id = intent.reminderRoll() ?: return
        if (tapsReady) channel.invokeMethod("tap", id) else pendingRoll = id
    }

    override fun onRequestPermissionsResult(
        requestCode: Int, permissions: Array<out String>, grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != notificationRequest) return
        val reply = permissionReply ?: return
        permissionReply = null
        try {
            reply.success(reminders.optIn(grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED))
        } catch (_: RuntimeException) {
            reply.error("reminder_unavailable", "Cannot enable reminders", null)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "after_the_click/reminders")
        channel.setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "initialRoll" -> {
                        tapsReady = true
                        result.success(pendingRoll)
                        pendingRoll = null
                    }
                    "enabled" -> result.success(reminders.enabled())
                    "setEnabled" -> {
                        val enable = call.arguments == true
                        check(permissionReply == null)
                        if (enable && Build.VERSION.SDK_INT >= 33 &&
                            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
                                PackageManager.PERMISSION_GRANTED) {
                            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), notificationRequest)
                            permissionReply = result
                        } else {
                            result.success(reminders.optIn(enable))
                        }
                    }
                    "sync" -> {
                        reminders.sync(requireNotNull(call.arguments<Map<String, Number>>()))
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (_: RuntimeException) {
                result.error("reminder_unavailable", "Cannot schedule reminders", null)
            }
        }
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
