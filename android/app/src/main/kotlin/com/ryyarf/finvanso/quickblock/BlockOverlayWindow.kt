package com.ryyarf.finvanso.quickblock

import android.content.Context
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.view.WindowManager
import android.widget.Button
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

object BlockOverlayWindow {
    private const val TAG = "QuickBlock"
    private const val AUTO_DISMISS_MS = 5_000L

    private var overlayView: View? = null
    private var windowManager: WindowManager? = null
    private val handler = Handler(Looper.getMainLooper())
    private var countdownView: TextView? = null
    private var endsAt: Long = 0L
    private var autoDismissRunnable: Runnable? = null

    private val ticker = object : Runnable {
        override fun run() {
            val remaining = endsAt - System.currentTimeMillis()
            if (remaining <= 0L) {
                hide()
                return
            }
            countdownView?.text = formatRemaining(remaining)
            handler.postDelayed(this, 1000L)
        }
    }

    fun show(context: Context, packageName: String, endsAtMillis: Long) {
        val appContext = context.applicationContext
        endsAt = endsAtMillis

        if (overlayView != null) {
            countdownView?.text = formatRemaining(endsAt - System.currentTimeMillis())
            scheduleAutoDismiss()
            return
        }

        val wm = appContext.getSystemService(Context.WINDOW_SERVICE) as? WindowManager
            ?: return
        windowManager = wm

        val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_SYSTEM_ALERT
        }

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            type,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_DIM_BEHIND,
            PixelFormat.TRANSLUCENT
        ).apply {
            dimAmount = 0.7f
            gravity = Gravity.CENTER
        }

        val view = buildPopup(appContext, packageName)
        try {
            wm.addView(view, params)
            overlayView = view
            Log.d(TAG, "overlay shown")
            handler.removeCallbacks(ticker)
            handler.post(ticker)
            scheduleAutoDismiss()
        } catch (t: Throwable) {
            Log.e(TAG, "failed to add overlay", t)
            overlayView = null
            windowManager = null
        }
    }

    fun hide() {
        handler.removeCallbacks(ticker)
        autoDismissRunnable?.let { handler.removeCallbacks(it) }
        autoDismissRunnable = null

        val view = overlayView ?: return
        try {
            windowManager?.removeView(view)
        } catch (t: Throwable) {
            Log.w(TAG, "remove overlay failed", t)
        }
        overlayView = null
        windowManager = null
        countdownView = null
    }

    private fun scheduleAutoDismiss() {
        autoDismissRunnable?.let { handler.removeCallbacks(it) }
        val r = Runnable { hide() }
        autoDismissRunnable = r
        handler.postDelayed(r, AUTO_DISMISS_MS)
    }

    private fun buildPopup(context: Context, packageName: String): View {
        val density = context.resources.displayMetrics.density
        fun dp(v: Int): Int = (v * density).toInt()

        val card = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(dp(24), dp(28), dp(24), dp(20))
            background = GradientDrawable().apply {
                cornerRadius = dp(24).toFloat()
                colors = intArrayOf(
                    Color.parseColor("#6366F1"),
                    Color.parseColor("#8B5CF6")
                )
                orientation = GradientDrawable.Orientation.TL_BR
            }
        }

        val lockIcon = TextView(context).apply {
            text = "🔒"
            textSize = 44f
            gravity = Gravity.CENTER
        }

        val title = TextView(context).apply {
            text = "Aplikasi Diblokir"
            setTextColor(Color.WHITE)
            textSize = 20f
            setTypeface(typeface, android.graphics.Typeface.BOLD)
            gravity = Gravity.CENTER
            setPadding(0, dp(12), 0, dp(4))
        }

        val subtitle = TextView(context).apply {
            text = "Fokus dulu — cegah overtrade,\nbangun konsistensi."
            setTextColor(Color.parseColor("#E0E0FF"))
            textSize = 13f
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, dp(18))
        }

        countdownView = TextView(context).apply {
            text = formatRemaining(endsAt - System.currentTimeMillis())
            setTextColor(Color.WHITE)
            textSize = 36f
            gravity = Gravity.CENTER
            setTypeface(typeface, android.graphics.Typeface.BOLD)
        }

        val unblockLabel = TextView(context).apply {
            val fmt = SimpleDateFormat("EEEE, HH:mm", Locale.getDefault())
            text = "Tersedia kembali pada\n${fmt.format(Date(endsAt))}"
            setTextColor(Color.parseColor("#E0E0FF"))
            textSize = 12f
            gravity = Gravity.CENTER
            setPadding(0, dp(6), 0, dp(18))
        }

        val okButton = Button(context).apply {
            text = "Mengerti"
            setTextColor(Color.parseColor("#6366F1"))
            isAllCaps = false
            textSize = 14f
            setTypeface(typeface, android.graphics.Typeface.BOLD)
            background = GradientDrawable().apply {
                cornerRadius = dp(14).toFloat()
                setColor(Color.WHITE)
            }
            setOnClickListener { hide() }
        }

        card.addView(lockIcon)
        card.addView(title)
        card.addView(subtitle)
        card.addView(countdownView)
        card.addView(unblockLabel)
        card.addView(
            okButton,
            LinearLayout.LayoutParams(dp(180), dp(44))
        )

        val container = FrameLayout(context).apply {
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT
            )
        }
        val cardParams = FrameLayout.LayoutParams(
            dp(300),
            ViewGroup.LayoutParams.WRAP_CONTENT
        ).apply { gravity = Gravity.CENTER }
        container.addView(card, cardParams)
        return container
    }

    private fun formatRemaining(millis: Long): String {
        if (millis <= 0L) return "00:00:00"
        val totalSeconds = millis / 1000L
        val hours = totalSeconds / 3600L
        val minutes = (totalSeconds % 3600L) / 60L
        val seconds = totalSeconds % 60L
        return String.format(Locale.getDefault(), "%02d:%02d:%02d", hours, minutes, seconds)
    }
}
