package com.rizqullahsaptr.sela

import android.Manifest
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import org.json.JSONObject

internal object StudyReminders {
    private const val CHANNEL = "study-reminders"
    private const val ACTION = "sela.action.STUDY_REMINDER"

    fun preferences(context: Context) = context.getSharedPreferences("sela-planner", Context.MODE_PRIVATE)

    private fun alarms(context: Context) = context.getSystemService(AlarmManager::class.java)
    private fun notifications(context: Context) = context.getSystemService(NotificationManager::class.java)

    fun allowed(context: Context): Boolean {
        val manager = notifications(context)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL, "Pengingat belajar", NotificationManager.IMPORTANCE_DEFAULT)
            )
            if (manager.getNotificationChannel(CHANNEL)?.importance == NotificationManager.IMPORTANCE_NONE) {
                return false
            }
        }
        return manager.areNotificationsEnabled()
    }

    fun epochs(context: Context): String {
        val entries = JSONObject()
        val stored = reminders(context)
        for (id in stored.keys()) entries.put(id, stored.getJSONObject(id).getLong("epoch"))
        return entries.toString()
    }

    fun schedule(context: Context, id: String, name: String, epoch: Long) {
        require(epoch > System.currentTimeMillis()) { "Pilih waktu yang belum lewat." }
        val stored = reminders(context)
        val previous = stored.optJSONObject(id)
        val next = JSONObject().put("name", name).put("epoch", epoch)
        stored.put(id, next)
        store(context, stored)
        try {
            arm(context, id, epoch)
        } catch (error: RuntimeException) {
            if (previous == null) stored.remove(id) else stored.put(id, previous)
            store(context, stored)
            throw error
        }
    }

    fun cancel(context: Context, id: String) {
        val stored = reminders(context)
        stored.remove(id)
        store(context, stored)
        alarms(context).cancel(alarmIntent(context, id, 0))
        notifications(context).cancel(id, 0)
    }

    fun restore(context: Context) {
        val stored = reminders(context)
        val ids = stored.keys().asSequence().toList()
        val now = System.currentTimeMillis()
        for (id in ids) {
            val epoch = stored.getJSONObject(id).getLong("epoch")
            if (epoch > now) arm(context, id, epoch) else stored.remove(id)
        }
        store(context, stored)
    }

    fun deliver(context: Context, id: String, epoch: Long) {
        val stored = reminders(context)
        val reminder = stored.optJSONObject(id) ?: return
        if (reminder.getLong("epoch") != epoch) return
        stored.remove(id)
        store(context, stored)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) return
        if (!allowed(context)) return

        val launch = PendingIntent.getActivity(
            context, 0, Intent(context, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        val name = reminder.getString("name")
        val message = "Saatnya belajar di $name."
        notifications(context).notify(
            id, 0, builder
                .setSmallIcon(R.drawable.sela_notification)
                .setContentTitle("Waktunya belajar")
                .setContentText(message)
                .setStyle(Notification.BigTextStyle().bigText(message))
                .setContentIntent(launch)
                .setAutoCancel(true)
                .build()
        )
    }

    private fun reminders(context: Context) =
        JSONObject(preferences(context).getString("reminders", "{}") ?: "{}")

    private fun store(context: Context, reminders: JSONObject) {
        check(preferences(context).edit().putString("reminders", reminders.toString()).commit()) {
            "Jadwal pengingat tidak dapat disimpan."
        }
    }

    private fun arm(context: Context, id: String, epoch: Long) {
        alarms(context).setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, epoch, alarmIntent(context, id, epoch))
    }

    private fun alarmIntent(context: Context, id: String, epoch: Long): PendingIntent {
        val intent = Intent(context, StudyReminderReceiver::class.java)
            .setAction(ACTION)
            .setData(Uri.Builder().scheme("sela").authority("reminder").appendPath(id).build())
            .putExtra("epoch", epoch)
        return PendingIntent.getBroadcast(
            context, 0, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    fun receive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED -> restore(context)
            ACTION -> intent.data?.lastPathSegment?.let {
                deliver(context, it, intent.getLongExtra("epoch", 0))
            }
        }
    }
}

class StudyReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        StudyReminders.receive(context, intent)
    }
}
