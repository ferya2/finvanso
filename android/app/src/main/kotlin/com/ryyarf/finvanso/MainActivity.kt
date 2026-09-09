package com.ryyarf.finvanso

import com.ryyarf.finvanso.quickblock.BlockedAppsRepository
import com.ryyarf.finvanso.quickblock.InstalledAppsHelper
import com.ryyarf.finvanso.quickblock.Mt5BalanceReader
import com.ryyarf.finvanso.quickblock.PermissionHelper
// import com.ryyarf.finvanso.quickblock.QuickBlockForegroundService
import com.ryyarf.finvanso.quickblock.ServiceHeartbeat
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.ryyarf.finvanso/quick_block"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Quick Block native features are DISABLED for the first Play Store release
        // (accessibility/overlay/foreground-service permissions are not declared in
        // the manifest yet). Do not auto-start the foreground service on restart, or
        // the released app would crash with a missing-declaration error.
        // Re-enable this together with the manifest <service> blocks later.
        // if (BlockedAppsRepository.isActive(applicationContext)) {
        //     QuickBlockForegroundService.start(applicationContext)
        // }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getInstalledApps" -> {
                        try {
                            result.success(InstalledAppsHelper.getLaunchableApps(applicationContext))
                        } catch (t: Throwable) {
                            result.error("APPS_ERROR", t.message, null)
                        }
                    }
                    "getPermissionStatus" -> {
                        result.success(
                            mapOf(
                                "usageAccess" to PermissionHelper.hasUsageAccess(applicationContext),
                                "accessibility" to PermissionHelper.isAccessibilityEnabled(applicationContext),
                                "overlay" to PermissionHelper.hasOverlayPermission(applicationContext),
                                "serviceHealthy" to ServiceHeartbeat.isHealthy(applicationContext),
                                "batteryUnrestricted" to
                                    PermissionHelper.isIgnoringBatteryOptimizations(applicationContext)
                            )
                        )
                    }
                    "requestDisableBatteryOptimization" -> {
                        PermissionHelper.requestIgnoreBatteryOptimizations(applicationContext)
                        result.success(null)
                    }
                    "openAutoStartSettings" -> {
                        val opened = PermissionHelper.openAutoStartSettings(applicationContext)
                        result.success(opened)
                    }
                    "openUsageAccessSettings" -> {
                        PermissionHelper.openUsageAccessSettings(applicationContext)
                        result.success(null)
                    }
                    "openAccessibilitySettings" -> {
                        PermissionHelper.openAccessibilitySettings(applicationContext)
                        result.success(null)
                    }
                    "openOverlaySettings" -> {
                        PermissionHelper.openOverlaySettings(applicationContext)
                        result.success(null)
                    }
                    "startBlock" -> {
                        // Disabled for first release (service not declared in manifest).
                        result.error(
                            "DISABLED",
                            "Quick Block belum tersedia di build ini.",
                            null
                        )
                    }
                    "stopBlock" -> {
                        // Disabled for first release.
                        result.success(null)
                    }
                    "getBrokerBalance" -> {
                        // Latest MT5 "Saldo" read by the accessibility service.
                        result.success(Mt5BalanceReader.cachedBalance(applicationContext))
                    }
                    "getActiveSession" -> {
                        if (!BlockedAppsRepository.isActive(applicationContext)) {
                            result.success(null)
                        } else {
                            result.success(
                                mapOf(
                                    "packages" to BlockedAppsRepository
                                        .getBlockedPackages(applicationContext)
                                        .toList(),
                                    "startsAt" to BlockedAppsRepository.getStartsAt(applicationContext),
                                    "endsAt" to BlockedAppsRepository.getEndsAt(applicationContext)
                                )
                            )
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
