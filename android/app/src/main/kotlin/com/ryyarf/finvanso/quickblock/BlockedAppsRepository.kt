package com.ryyarf.finvanso.quickblock

import android.content.Context
import android.content.SharedPreferences

object BlockedAppsRepository {
    private const val PREFS = "finvanso_quick_block"
    private const val KEY_PACKAGES = "packages"
    private const val KEY_STARTS_AT = "starts_at"
    private const val KEY_ENDS_AT = "ends_at"

    private fun prefs(context: Context): SharedPreferences =
        context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun saveSession(context: Context, packages: List<String>, startsAt: Long, endsAt: Long) {
        prefs(context).edit()
            .putStringSet(KEY_PACKAGES, packages.toSet())
            .putLong(KEY_STARTS_AT, startsAt)
            .putLong(KEY_ENDS_AT, endsAt)
            .apply()
    }

    fun clearSession(context: Context) {
        prefs(context).edit()
            .remove(KEY_PACKAGES)
            .remove(KEY_STARTS_AT)
            .remove(KEY_ENDS_AT)
            .apply()
    }

    fun getBlockedPackages(context: Context): Set<String> {
        if (!isActive(context)) return emptySet()
        return prefs(context).getStringSet(KEY_PACKAGES, emptySet()) ?: emptySet()
    }

    fun getStartsAt(context: Context): Long = prefs(context).getLong(KEY_STARTS_AT, 0L)

    fun getEndsAt(context: Context): Long = prefs(context).getLong(KEY_ENDS_AT, 0L)

    fun isActive(context: Context): Boolean {
        val ends = getEndsAt(context)
        if (ends <= 0L) return false
        if (System.currentTimeMillis() >= ends) {
            clearSession(context)
            return false
        }
        return true
    }

    fun isBlocked(context: Context, packageName: String): Boolean =
        isActive(context) && getBlockedPackages(context).contains(packageName)
}
