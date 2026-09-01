package com.ryyarf.finvanso.quickblock

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.Log
import androidx.core.app.NotificationCompat
import com.ryyarf.finvanso.R

class QuickBlockForegroundService : Service() {
    companion object {
        private const val TAG = "QuickBlock"
        const val NOTIFICATION_ID = 7331
        const val CHANNEL_ID = "quick_block_session"
        private const val TICK_MS = 10_000L

        fun start(context: Context) {
            val intent = Intent(context, QuickBlockForegroundService::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        fun stop(context: Context) {
            val intent = Intent(context, QuickBlockForegroundService::class.java)
            context.stopService(intent)
        }
    }

    private val handler = Handler(Looper.getMainLooper())
    private val ticker = object : Runnable {
        override fun run() {
            if (!BlockedAppsRepository.isActive(this@QuickBlockForegroundService)) {
                Log.d(TAG, "session expired, stopping foreground service")
                stopForegroundCompat()
                stopSelf()
                return
            }
            refreshNotification()
            handler.postDelayed(this, TICK_MS)
        }
    }

    override fun onCreate() {
        super.onCreate()
        createChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (!BlockedAppsRepository.isActive(this)) {
            stopForegroundCompat()
            stopSelf()
            return START_NOT_STICKY
        }
        startForeground(NOTIFICATION_ID, buildNotification())
        handler.removeCallbacks(ticker)
        handler.postDelayed(ticker, TICK_MS)
        Log.d(TAG, "foreground service started")
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        handler.removeCallbacks(ticker)
        Log.d(TAG, "foreground service destroyed")
        super.onDestroy()
    }

    private fun createChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
            if (nm.getNotificationChannel(CHANNEL_ID) == null) {
                val channel = NotificationChannel(
                    CHANNEL_ID,
                    "Quick Block Aktif",
                    NotificationManager.IMPORTANCE_LOW
                ).apply {
                    description = "Notifikasi saat sesi Quick Block berjalan"
                    setShowBadge(false)
                    enableVibration(false)
                    setSound(null, null)
                }
                nm.createNotificationChannel(channel)
            }
        }
    }

    private fun refreshNotification() {
        val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
        nm.notify(NOTIFICATION_ID, buildNotification())
    }

    private fun buildNotification(): Notification {
        val endsAt = BlockedAppsRepository.getEndsAt(this)
        val packages = BlockedAppsRepository.getBlockedPackages(this)
        val remainingMs = endsAt - System.currentTimeMillis()
        val remainingMinutes = (remainingMs / 60_000L).coerceAtLeast(0L)
        val hours = remainingMinutes / 60L
        val minutes = remainingMinutes % 60L

        val sisa = when {
            hours > 0L -> "${hours}j ${minutes}m"
            minutes > 0L -> "${minutes}m"
            else -> "<1m"
        }

        val openIntent = packageManager.getLaunchIntentForPackage(packageName)
        val pi = if (openIntent != null) {
            PendingIntent.getActivity(
                this, 0, openIntent,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
            )
        } else null

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle("Quick Block Aktif")
            .setContentText("${packages.size} aplikasi diblokir • sisa $sisa")
            .setOngoing(true)
            .setSilent(true)
            .setShowWhen(false)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .apply { if (pi != null) setContentIntent(pi) }
            .build()
    }

    @Suppress("DEPRECATION")
    private fun stopForegroundCompat() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            stopForeground(true)
        }
    }
}
