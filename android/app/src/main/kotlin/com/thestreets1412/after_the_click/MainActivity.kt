package com.thestreets1412.after_the_click

import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.media.AudioAttributes
import android.media.SoundPool
import android.view.HapticFeedbackConstants
import android.view.KeyEvent
import io.flutter.FlutterInjector
import android.hardware.camera2.CaptureRequest
import androidx.camera.camera2.interop.Camera2CameraControl
import androidx.camera.camera2.interop.Camera2CameraInfo
import androidx.camera.camera2.interop.CaptureRequestOptions
import androidx.camera.camera2.interop.ExperimentalCamera2Interop
import androidx.camera.core.CameraSelector
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.MethodCall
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
    private var shutter: MethodChannel? = null
    private var armed = false
    private var resumed = false
    private val heldKeys = mutableSetOf<Int>()
    private var sounds: SoundPool? = null
    private var shutterClip = 0
    private var windClip = 0

    override fun onResume() {
        super.onResume()
        resumed = true
    }

    override fun onPause() {
        resumed = false
        heldKeys.clear()
        super.onPause()
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        val key = event.keyCode
        if (key == KeyEvent.KEYCODE_VOLUME_UP || key == KeyEvent.KEYCODE_VOLUME_DOWN) {
            if (event.action == KeyEvent.ACTION_UP && heldKeys.remove(key)) return true
            if (heldKeys.contains(key)) return true
            if (armed && resumed && hasWindowFocus() && event.action == KeyEvent.ACTION_DOWN &&
                event.repeatCount == 0 && !event.isCanceled) {
                heldKeys.add(key)
                shutter?.invokeMethod("press", null)
                return true
            }
        }
        return super.dispatchKeyEvent(event)
    }

    private fun loadClip(name: String): Int {
        val asset = FlutterInjector.instance().flutterLoader()
            .getLookupKeyForAsset("assets/sounds/$name.wav")
        return assets.openFd(asset).use { sounds?.load(it, 1) ?: 0 }
    }

    private fun connectShutter(engine: FlutterEngine) {
        runCatching {
            sounds = SoundPool.Builder().setMaxStreams(2).setAudioAttributes(
                AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build()
            ).build()
            shutterClip = loadClip("shutter")
            windClip = loadClip("wind")
        }
        shutter = MethodChannel(engine.dartExecutor.binaryMessenger, "after_the_click/shutter")
        shutter?.setMethodCallHandler { call, result ->
            when (call.method) {
                "arm" -> armed = call.arguments == true
                "feedback" -> if (resumed && hasWindowFocus()) {
                    val wind = call.argument<Boolean>("wind") == true
                    if (call.argument<Boolean>("vibration") == true) {
                        window.decorView.performHapticFeedback(
                            if (wind) HapticFeedbackConstants.CLOCK_TICK else HapticFeedbackConstants.VIRTUAL_KEY
                        )
                    }
                    if (call.argument<Boolean>("sound") == true) {
                        val clip = if (wind) windClip else shutterClip
                        if (clip != 0) sounds?.play(clip, 1f, 1f, 1, 0, 1f)
                    }
                }
                else -> return@setMethodCallHandler result.notImplemented()
            }
            result.success(null)
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        armed = false
        shutter?.setMethodCallHandler(null)
        shutter = null
        sounds?.release()
        sounds = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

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

    // Reuse the plugin's lifecycle camera. Never open a second CameraDevice.
    @androidx.annotation.OptIn(ExperimentalCamera2Interop::class)
    private fun focusLens(call: MethodCall, result: MethodChannel.Result) {
        val id = requireNotNull(call.argument<String>("id"))
        val distance = call.argument<Double>("position")
        val provider = ProcessCameraProvider.getInstance(this).get()
        val info = provider.availableCameraInfos.first { Camera2CameraInfo.from(it).cameraId == id }
        val optics = Camera2CameraInfo.from(info)
        val nearest = optics.getCameraCharacteristic(CameraCharacteristics.LENS_INFO_MINIMUM_FOCUS_DISTANCE) ?: 0f
        val modes = optics.getCameraCharacteristic(CameraCharacteristics.CONTROL_AF_AVAILABLE_MODES)
        val manual = optics.getCameraCharacteristic(CameraCharacteristics.REQUEST_AVAILABLE_CAPABILITIES)
            ?.contains(CameraCharacteristics.REQUEST_AVAILABLE_CAPABILITIES_MANUAL_SENSOR) == true
        if (!manual || nearest <= 0f || modes?.contains(CaptureRequest.CONTROL_AF_MODE_OFF) != true) {
            result.success(false)
            return
        }
        if (call.argument<Boolean>("probe") == true) {
            result.success(true)
            return
        }
        val selector = CameraSelector.Builder().addCameraFilter { cameras ->
            cameras.filter { Camera2CameraInfo.from(it).cameraId == id }
        }.build()
        val camera = provider.bindToLifecycle(this, selector)
        val control = Camera2CameraControl.from(camera.cameraControl)
        val future = if (distance == null) control.clearCaptureRequestOptions()
        else control.addCaptureRequestOptions(CaptureRequestOptions.Builder()
            .setCaptureRequestOption(CaptureRequest.CONTROL_AF_MODE, CaptureRequest.CONTROL_AF_MODE_OFF)
            .setCaptureRequestOption(CaptureRequest.LENS_FOCUS_DISTANCE, nearest * (1f - distance.toFloat().coerceIn(0f,1f)))
            .build())
        future.addListener({
            try {
                future.get()
                result.success(true)
            } catch (_: Exception) {
                result.error("focus_failed", "Lens unavailable", null)
            }
        }, ContextCompat.getMainExecutor(this))
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        connectShutter(flutterEngine)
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
                        "focusLens" -> focusLens(call, result)
                        "hasFlash" -> {
                            val id = requireNotNull(call.argument<String>("id"))
                            val manager = getSystemService(CAMERA_SERVICE) as? CameraManager
                            val info = manager?.getCameraCharacteristics(id)
                            result.success(info?.get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true)
                        }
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
