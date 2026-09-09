package com.ryyarf.finvanso.quickblock

import android.accessibilityservice.AccessibilityService
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.view.accessibility.AccessibilityEvent

class AppBlockerAccessibilityService : AccessibilityService() {

    companion object {
        private const val TAG = "QuickBlock"
        private const val POLL_INTERVAL_MS = 600L
        private const val DEBOUNCE_MS = 1500L
    }

    private var lastBlockedPackage: String? = null
    private var lastBlockedAt: Long = 0L
    private var lastMt5ReadAt: Long = 0L

    private val handler = Handler(Looper.getMainLooper())
    private val poller = object : Runnable {
        override fun run() {
            try {
                ServiceHeartbeat.write(this@AppBlockerAccessibilityService)
                pollForegroundApp()
            } catch (t: Throwable) {
                Log.w(TAG, "poll error", t)
            } finally {
                if (BlockedAppsRepository.isActive(this@AppBlockerAccessibilityService)) {
                    handler.postDelayed(this, POLL_INTERVAL_MS)
                }
            }
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        Log.d(TAG, "AccessibilityService connected")
        ServiceHeartbeat.write(this)
        startPollingIfNeeded()
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        ServiceHeartbeat.write(this)

        if (event.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED &&
            event.eventType != AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED
        ) return

        val packageName = event.packageName?.toString() ?: return
        Log.d(TAG, "accessibility event pkg=$packageName type=${event.eventType}")

        // Scalping Guard auto-PnL: read MT5's on-screen "Saldo" (Balance) while
        // MetaTrader is visible. Independent of any block session; debounced so
        // constant price ticks don't cause a traversal storm.
        if (packageName == Mt5BalanceReader.MT5_PACKAGE) {
            val now = System.currentTimeMillis()
            if (now - lastMt5ReadAt > 2500L) {
                lastMt5ReadAt = now
                try {
                    Mt5BalanceReader.readFrom(applicationContext, rootInActiveWindow)
                } catch (t: Throwable) {
                    Log.w(TAG, "mt5 read error", t)
                }
            }
        }

        evaluate(packageName)
        startPollingIfNeeded()
    }

    private fun startPollingIfNeeded() {
        handler.removeCallbacks(poller)
        if (BlockedAppsRepository.isActive(this)) {
            handler.postDelayed(poller, POLL_INTERVAL_MS)
        }
    }

    private fun pollForegroundApp() {
        if (!BlockedAppsRepository.isActive(this)) return
        val pkg = currentForegroundPackage() ?: return
        evaluate(pkg)
    }

    private fun currentForegroundPackage(): String? {
        val usm = getSystemService(Context.USAGE_STATS_SERVICE) as? UsageStatsManager
            ?: return null
        val now = System.currentTimeMillis()
        val events = usm.queryEvents(now - 5_000L, now + 1_000L)
        val ev = UsageEvents.Event()
        var lastPkg: String? = null
        while (events.hasNextEvent()) {
            events.getNextEvent(ev)
            val isMoveToForeground =
                ev.eventType == UsageEvents.Event.MOVE_TO_FOREGROUND ||
                    (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
                        ev.eventType == UsageEvents.Event.ACTIVITY_RESUMED)
            if (isMoveToForeground) {
                lastPkg = ev.packageName
            }
        }
        return lastPkg
    }

    private fun evaluate(packageName: String) {
        if (packageName.isBlank()) return
        if (packageName == applicationContext.packageName) return
        if (packageName == "android" || packageName.startsWith("com.android.systemui")) return

        if (!BlockedAppsRepository.isActive(this)) {
            lastBlockedPackage = null
            return
        }

        if (!BlockedAppsRepository.isBlocked(this, packageName)) {
            lastBlockedPackage = null
            return
        }

        val now = System.currentTimeMillis()
        if (packageName == lastBlockedPackage && now - lastBlockedAt < DEBOUNCE_MS) {
            return
        }
        lastBlockedPackage = packageName
        lastBlockedAt = now

        Log.d(TAG, "blocking $packageName")
        performGlobalAction(GLOBAL_ACTION_HOME)

        BlockOverlayWindow.show(
            this,
            packageName,
            BlockedAppsRepository.getEndsAt(this)
        )
    }

    override fun onInterrupt() {
        // No-op
    }

    override fun onDestroy() {
        handler.removeCallbacks(poller)
        super.onDestroy()
    }
}
