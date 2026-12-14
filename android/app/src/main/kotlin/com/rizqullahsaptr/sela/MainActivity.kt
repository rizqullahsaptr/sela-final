package com.rizqullahsaptr.sela

import android.Manifest
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private data class PendingSchedule(
        val id: String,
        val name: String,
        val epoch: Long,
        val result: MethodChannel.Result
    )

    private var awaitingPermission: PendingSchedule? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sela/planner")
            .setMethodCallHandler(::handle)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sela/profile")
            .setMethodCallHandler(::handleProfile)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sela/links")
            .setMethodCallHandler { call, result ->
                if (call.method != "openHttps") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val url = (call.arguments as? String)?.let(Uri::parse)
                if (url == null || url.scheme != "https" || url.host.isNullOrBlank()) {
                    result.success(false)
                    return@setMethodCallHandler
                }
                try {
                    startActivity(Intent(Intent.ACTION_VIEW, url).addCategory(Intent.CATEGORY_BROWSABLE))
                    result.success(true)
                } catch (_: ActivityNotFoundException) {
                    result.success(false)
                }
            }
    }

    @Suppress("DEPRECATION")
    private fun handleProfile(call: MethodCall, result: MethodChannel.Result) {
        val profile = getSharedPreferences("sela-profile", MODE_PRIVATE)
        try {
            when (call.method) {
                "read" -> result.success(mapOf(
                    "signedIn" to profile.getBoolean("demoSignedIn", false),
                    "displayName" to profile.getString("displayName", "Pelajar Sela"),
                    "notificationEnabled" to StudyReminders.allowed(this),
                    "version" to packageManager.getPackageInfo(packageName, 0).versionName
                ))
                "saveDemo" -> {
                    val signedIn = requireNotNull(call.argument<Boolean>("signedIn"))
                    val displayName = requireNotNull(call.argument<String>("displayName")).trim()
                    require(displayName.isNotEmpty() && displayName.length <= 160)
                    check(profile.edit().putBoolean("demoSignedIn", signedIn)
                        .putString("displayName", displayName).commit())
                    result.success(null)
                }
                "readAccountSession" -> result.success(profile.getString("accountSession", null))
                "saveAccountSession" -> {
                    val session = call.arguments as? String
                    require(session == null || session.matches(Regex("[a-f0-9]{64}")))
                    check(profile.edit().putString("accountSession", session).commit())
                    result.success(null)
                }
                "openNotificationSettings" -> {
                    val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                            .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                    } else {
                        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", packageName, null))
                    }
                    try {
                        startActivity(intent)
                        result.success(true)
                    } catch (_: ActivityNotFoundException) {
                        result.success(false)
                    }
                }
                else -> result.notImplemented()
            }
        } catch (error: RuntimeException) {
            result.error("profile", error.message, null)
        }
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        val preferences = StudyReminders.preferences(this)
        try {
            when (call.method) {
                "read" -> result.success(mapOf(
                    "saved" to preferences.getString("saved", "[]"),
                    "places" to preferences.getString("places", "[]"),
                    "catalog" to preferences.getString("catalog", "[]"),
                    "reminders" to StudyReminders.epochs(this)
                ))
                "reminders" -> result.success(StudyReminders.epochs(this))
                "saveBookmarks", "savePlaces", "saveCatalog" -> {
                    val key = when (call.method) {
                        "saveBookmarks" -> "saved"
                        "savePlaces" -> "places"
                        else -> "catalog"
                    }
                    val payload = call.arguments as String
                    check(preferences.edit().putString(key, payload).commit()) {
                        "Perubahan tidak dapat disimpan di perangkat."
                    }
                    result.success(null)
                }
                "schedule" -> {
                    val id = requireNotNull(call.argument<String>("id"))
                    val name = requireNotNull(call.argument<String>("name"))
                    val epoch = requireNotNull(call.argument<Number>("epoch")).toLong()
                    val pending = PendingSchedule(id, name, epoch, result)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                        checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
                    ) {
                        awaitingPermission = pending
                        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 110)
                    } else {
                        schedule(pending)
                    }
                }
                "cancel" -> {
                    StudyReminders.cancel(this, call.arguments as String)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (error: RuntimeException) {
            result.error("planner", error.message, null)
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != 110) return
        val pending = awaitingPermission ?: return
        awaitingPermission = null
        schedule(pending)
    }

    private fun schedule(pending: PendingSchedule) {
        if (!StudyReminders.allowed(this)) {
            pending.result.error("permission", "Aktifkan notifikasi Sela di pengaturan Android.", null)
            return
        }

        try {
            StudyReminders.schedule(this, pending.id, pending.name, pending.epoch)
            pending.result.success(null)
        } catch (error: RuntimeException) {
            pending.result.error("schedule", error.message, null)
        }
    }
}
