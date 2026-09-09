package com.ryyarf.finvanso.quickblock

import android.content.Context
import android.graphics.Rect
import android.util.Log
import android.view.accessibility.AccessibilityNodeInfo

/**
 * Reads the MetaTrader 5 account "Saldo" (Balance) off the Trade tab through
 * the accessibility tree and caches it for the Flutter side (Scalping Guard
 * auto-PnL). MT5 (IDR) renders the amount as e.g. "200 000.00" — space
 * thousands separator, dot decimal — with an Indonesian label ("Saldo:").
 *
 * The cache is a small private prefs file that MainActivity reads on demand
 * (via the `getBrokerBalance` MethodChannel call), avoiding cross-language
 * SharedPreferences double-encoding issues.
 */
object Mt5BalanceReader {
    const val MT5_PACKAGE = "net.metaquotes.metatrader5"

    private const val TAG = "Mt5BalanceReader"
    private const val PREFS = "scalping_guard"
    private const val KEY_BALANCE = "mt5_balance"
    private const val KEY_TS = "mt5_balance_ts"

    // A currency amount like "0.00", "200 000.00", "-189 418.51".
    private val amount = Regex("-?\\d[\\d\\s\\u00A0]*\\.\\d{2}")

    fun readFrom(context: Context, root: AccessibilityNodeInfo?) {
        if (root == null) return
        val nodes = ArrayList<Pair<String, Rect>>()
        collect(root, nodes)
        if (nodes.isEmpty()) return

        val saldo = nodes.firstOrNull {
            it.first.trim().startsWith("Saldo", ignoreCase = true)
        } ?: return

        // The label node may already carry the value ("Saldo: 200 000.00"), or
        // the value sits in a separate node on the same row.
        val raw = amount.find(saldo.first.substringAfter(':', ""))?.value
            ?: nodes
                .asSequence()
                .filter { it !== saldo }
                .filter { amount.matches(it.first.trim()) }
                .filter {
                    it.second.centerY() in
                        (saldo.second.top - 8)..(saldo.second.bottom + 8)
                }
                .maxByOrNull { it.second.right }
                ?.first
            ?: return

        val value = raw.replace(Regex("[\\s\\u00A0]"), "").toDoubleOrNull() ?: return
        store(context, value)
        Log.d(TAG, "MT5 Saldo = $value")
    }

    private fun collect(node: AccessibilityNodeInfo?, out: MutableList<Pair<String, Rect>>) {
        if (node == null) return
        val text = node.text?.toString()
        if (!text.isNullOrBlank()) {
            val r = Rect()
            node.getBoundsInScreen(r)
            out.add(text to r)
        }
        for (i in 0 until node.childCount) {
            collect(node.getChild(i), out)
        }
    }

    private fun store(context: Context, balance: Double) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putString(KEY_BALANCE, balance.toString())
            .putLong(KEY_TS, System.currentTimeMillis())
            .apply()
    }

    /** The last cached reading as `{balance: Double, ts: Long}`, or null. */
    fun cachedBalance(context: Context): Map<String, Any>? {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val bal = prefs.getString(KEY_BALANCE, null)?.toDoubleOrNull() ?: return null
        return mapOf("balance" to bal, "ts" to prefs.getLong(KEY_TS, 0L))
    }
}
