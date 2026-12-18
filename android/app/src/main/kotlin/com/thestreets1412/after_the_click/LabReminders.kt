package com.thestreets1412.after_the_click

import android.Manifest
import android.annotation.SuppressLint
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build

private const val CHANNEL = "lab_ready"
private const val ENGLISH = "_english"
private const val OPT_IN = "opt_in"
private const val ACTION = "com.thestreets1412.after_the_click.VIEW_LAB."
private val rollId = Regex("[0-9a-f]{32}")

internal fun Intent.reminderRoll(): String? {
    if (flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return null
    val name = action ?: return null
    if (!name.startsWith(ACTION)) return null
    return name.removePrefix(ACTION).takeIf { rollId.matches(it) }
}

// Store only opaque IDs and deadlines. LocalLab remains authoritative.
internal class LabReminders(private val context: Context) {
    private val prefs = context.getSharedPreferences(CHANNEL, Context.MODE_PRIVATE)
    private val notifications = context.getSystemService(NotificationManager::class.java)!!
    private val alarms = context.getSystemService(AlarmManager::class.java)!!

    fun enabled(): Boolean {
        if (!prefs.getBoolean(OPT_IN, false) || !notifications.areNotificationsEnabled()) return false
        if (Build.VERSION.SDK_INT >= 33 &&
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
                PackageManager.PERMISSION_GRANTED) return false
        return Build.VERSION.SDK_INT < 26 ||
            notifications.getNotificationChannel(CHANNEL)?.importance != NotificationManager.IMPORTANCE_NONE
    }

    private val english get() = prefs.getBoolean(ENGLISH, false)

    private fun updateChannel() {
        if (Build.VERSION.SDK_INT >= 26) {
            val title = if (english) "Envelope ready" else "ซองพร้อมรับ"
            notifications.createNotificationChannel(
                NotificationChannel(CHANNEL, title, NotificationManager.IMPORTANCE_DEFAULT)
            )
        }
    }

    fun optIn(value: Boolean): Boolean {
        if (value) updateChannel()
        prefs.edit().putBoolean(OPT_IN, value).apply()
        if (!enabled()) {
            replace(emptyMap())
            notifications.cancelAll()
            return false
        }
        return true
    }

    private fun deadlines(): Map<String, Long> =
        prefs.all.filterKeys { rollId.matches(it) }.mapValues { it.value as Long }

    fun sync(incoming: Map<String, Number>) {
        val useEnglish = incoming.containsKey(ENGLISH)
        if (useEnglish != english) {
            prefs.edit().putBoolean(ENGLISH, useEnglish).apply()
            if (prefs.getBoolean(OPT_IN, false)) updateChannel()
        }
        // The lab can refresh first while Android is deferring an inexact alarm.
        val now = System.currentTimeMillis()
        val active = enabled()
        if (active) {
            for ((id, time) in deadlines()) {
                if (time <= now) post(id)
            }
        }
        val wanted = if (active) incoming.filter { (id, time) ->
            rollId.matches(id) && time.toLong() > now
        }.mapValues { it.value.toLong() } else emptyMap()
        if (wanted != deadlines()) replace(wanted)
        schedule(wanted)
    }

    private fun replace(entries: Map<String, Long>) {
        val edit = prefs.edit()
        for (id in deadlines().keys - entries.keys) edit.remove(id)
        for ((id, time) in entries) edit.putLong(id, time)
        edit.apply()
        if (entries.isEmpty()) alarms.cancel(alarm())
    }

    private fun alarm() = PendingIntent.getBroadcast(
        context, 0, Intent(context, LabReminderReceiver::class.java), PendingIntent.FLAG_IMMUTABLE
    )

    // One inexact wall-clock alarm covers every pending roll, including after reboot.
    private fun schedule(entries: Map<String, Long>) {
        val next = entries.values.minOrNull() ?: return
        alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next, alarm())
    }

    fun deliverDue() {
        if (!enabled()) {
            replace(emptyMap())
            return
        }
        val entries = deadlines().toMutableMap()
        val now = System.currentTimeMillis()
        for (id in entries.filterValues { it <= now }.keys) {
            post(id)
            entries.remove(id)
        }
        replace(entries)
        schedule(entries)
    }

    @SuppressLint("MissingPermission") // Checked in enabled(), receiver tolerates revocation.
    @Suppress("DEPRECATION")
    private fun post(id: String) {
        val target = Intent(context, MainActivity::class.java)
            .setAction(ACTION + id)
            .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        val tap = PendingIntent.getActivity(context, 0, target, PendingIntent.FLAG_IMMUTABLE)
        val builder = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(context, CHANNEL)
            else Notification.Builder(context)
        notifications.notify(id, 1, builder
            .setSmallIcon(android.R.drawable.ic_dialog_email)
            .setContentTitle("After the Click")
            .setContentText(if (english) "Your envelope is ready. Open the Lab to collect it."
                else "ซองพร้อมรับแล้ว เปิดแล็บเพื่อตรวจสถานะ")
            .setVisibility(Notification.VISIBILITY_PRIVATE)
            .setContentIntent(tap)
            .setAutoCancel(true)
            .build())
    }
}

class LabReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        try {
            LabReminders(context).deliverDue()
        } catch (_: RuntimeException) {
            // A revoked permission or unavailable scheduler must never block lab access.
        }
    }
}
