package com.ryyarf.finvanso.quickblock

import android.content.Context

object ServiceHeartbeat {
    private const val PREFS = "finvanso_quick_block"
    private const val KEY = "heartbeat_at"
    private const val STALE_MS = 10_000L

    fun write(context: Context) {
        context.applicationContext
            .getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putLong(KEY, System.currentTimeMillis())
            .apply()
    }

    fun lastHeartbeatAt(context: Context): Long =
        context.applicationContext
            .getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getLong(KEY, 0L)

    fun isHealthy(context: Context): Boolean {
        val last = lastHeartbeatAt(context)
        if (last == 0L) return false
        return System.currentTimeMillis() - last < STALE_MS
    }
}
