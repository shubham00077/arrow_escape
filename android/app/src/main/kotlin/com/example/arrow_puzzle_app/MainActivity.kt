package com.example.arrow_puzzle_app

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioManager
import android.os.Build
import android.os.Bundle
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.bluecore.arrow_puzzle/notifications"
    private val notifChannelId = "arrow_puzzle_progress"
    private var methodChannel: MethodChannel? = null
    private var pendingLevelFromIntent: Int? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        try {
            WindowCompat.setDecorFitsSystemWindows(window, false)
        } catch (e: Exception) {}
        super.onCreate(savedInstanceState)
        try {
            volumeControlStream = AudioManager.STREAM_MUSIC
        } catch (e: Exception) {}
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        try {
            createNotificationChannel()
            extractLevelFromIntent(intent)
        } catch (e: Exception) {}

        try {
            methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            methodChannel?.setMethodCallHandler { call, result ->
                when (call.method) {
                    "requestNotificationPermission" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            val granted = ContextCompat.checkSelfPermission(
                                this,
                                Manifest.permission.POST_NOTIFICATIONS
                            ) == PackageManager.PERMISSION_GRANTED
                            if (!granted) {
                                ActivityCompat.requestPermissions(
                                    this,
                                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                    1001
                                )
                            }
                        }
                        result.success(true)
                    }
                    "showLevelUnlockedNotification" -> {
                        val level = call.argument<Int>("level") ?: 1
                        val title = call.argument<String>("title") ?: "Arrow Puzzle"
                        val body = call.argument<String>("body") ?: "Tap to play now."
                        showLevelNotification(level, title, body)
                        result.success(true)
                    }
                    "getInitialNotificationLevel" -> {
                        val lvl = pendingLevelFromIntent
                        pendingLevelFromIntent = null
                        result.success(lvl)
                    }
                    else -> result.notImplemented()
                }
            }
        } catch (e: Exception) {}
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        try {
            if (intent.hasExtra("open_level")) {
                val lvl = intent.getIntExtra("open_level", 1)
                if (methodChannel != null) {
                    methodChannel?.invokeMethod("onNotificationTapped", lvl)
                } else {
                    pendingLevelFromIntent = lvl
                }
            }
        } catch (e: Exception) {}
    }

    private fun extractLevelFromIntent(intent: Intent?) {
        try {
            if (intent != null && intent.hasExtra("open_level")) {
                pendingLevelFromIntent = intent.getIntExtra("open_level", 1)
            }
        } catch (e: Exception) {}
    }

    private fun createNotificationChannel() {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val name = "Level Progress"
                val descriptionText = "Notifications for newly unlocked Arrow Puzzle levels"
                val importance = NotificationManager.IMPORTANCE_DEFAULT
                val channel = NotificationChannel(notifChannelId, name, importance).apply {
                    description = descriptionText
                }
                val notificationManager =
                    getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                notificationManager?.createNotificationChannel(channel)
            }
        } catch (e: Exception) {}
    }

    private fun showLevelNotification(level: Int, title: String, body: String) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                val granted = ContextCompat.checkSelfPermission(
                    this,
                    Manifest.permission.POST_NOTIFICATIONS
                ) == PackageManager.PERMISSION_GRANTED
                if (!granted) return
            }

            val launchIntent = Intent(this, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra("open_level", level)
            }
            val pendingFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            } else {
                PendingIntent.FLAG_UPDATE_CURRENT
            }
            val pendingIntent = PendingIntent.getActivity(this, level, launchIntent, pendingFlags)

            val notification = NotificationCompat.Builder(this, notifChannelId)
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle("Arrow Puzzle · $title")
                .setContentText(body)
                .setPriority(NotificationCompat.PRIORITY_DEFAULT)
                .setAutoCancel(true)
                .setContentIntent(pendingIntent)
                .build()

            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            manager?.notify(level, notification)
        } catch (e: Exception) {}
    }
}
