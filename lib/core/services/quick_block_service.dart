import 'dart:io';

import 'package:flutter/services.dart';

import '../models/blocked_app.dart';

class QuickBlockPermissionStatus {
  final bool usageAccess;
  final bool accessibility;
  final bool overlay;
  final bool serviceHealthy;
  final bool batteryUnrestricted;

  const QuickBlockPermissionStatus({
    required this.usageAccess,
    required this.accessibility,
    required this.overlay,
    required this.serviceHealthy,
    required this.batteryUnrestricted,
  });

  bool get allGranted => usageAccess && accessibility && overlay;

  factory QuickBlockPermissionStatus.fromMap(Map<dynamic, dynamic> map) {
    return QuickBlockPermissionStatus(
      usageAccess: map['usageAccess'] as bool? ?? false,
      accessibility: map['accessibility'] as bool? ?? false,
      overlay: map['overlay'] as bool? ?? false,
      serviceHealthy: map['serviceHealthy'] as bool? ?? false,
      batteryUnrestricted: map['batteryUnrestricted'] as bool? ?? false,
    );
  }

  factory QuickBlockPermissionStatus.empty() => const QuickBlockPermissionStatus(
        usageAccess: false,
        accessibility: false,
        overlay: false,
        serviceHealthy: false,
        batteryUnrestricted: false,
      );
}

class QuickBlockService {
  QuickBlockService._();
  static final QuickBlockService instance = QuickBlockService._();

  static const MethodChannel _channel =
      MethodChannel('com.ryyarf.finvanso/quick_block');

  bool get isSupported => Platform.isAndroid;

  Future<List<InstalledApp>> getInstalledApps() async {
    if (!isSupported) return const [];
    final result =
        await _channel.invokeMethod<List<dynamic>>('getInstalledApps') ?? const [];
    return result
        .whereType<Map<dynamic, dynamic>>()
        .map(InstalledApp.fromMap)
        .toList();
  }

  Future<QuickBlockPermissionStatus> getPermissionStatus() async {
    if (!isSupported) return QuickBlockPermissionStatus.empty();
    final result =
        await _channel.invokeMethod<Map<dynamic, dynamic>>('getPermissionStatus');
    if (result == null) return QuickBlockPermissionStatus.empty();
    return QuickBlockPermissionStatus.fromMap(result);
  }

  Future<void> openUsageAccessSettings() async {
    if (!isSupported) return;
    await _channel.invokeMethod('openUsageAccessSettings');
  }

  Future<void> openAccessibilitySettings() async {
    if (!isSupported) return;
    await _channel.invokeMethod('openAccessibilitySettings');
  }

  Future<void> openOverlaySettings() async {
    if (!isSupported) return;
    await _channel.invokeMethod('openOverlaySettings');
  }

  Future<void> requestDisableBatteryOptimization() async {
    if (!isSupported) return;
    await _channel.invokeMethod('requestDisableBatteryOptimization');
  }

  /// Returns true if a known OEM autostart screen was opened.
  Future<bool> openAutoStartSettings() async {
    if (!isSupported) return false;
    final opened = await _channel.invokeMethod<bool>('openAutoStartSettings');
    return opened ?? false;
  }

  Future<void> startBlock({
    required List<String> packages,
    required DateTime endsAt,
  }) async {
    if (!isSupported) return;
    await _channel.invokeMethod('startBlock', {
      'packages': packages,
      'endsAt': endsAt.millisecondsSinceEpoch,
    });
  }

  Future<void> stopBlock() async {
    if (!isSupported) return;
    await _channel.invokeMethod('stopBlock');
  }

  Future<BlockSession?> getActiveSession() async {
    if (!isSupported) return null;
    final result =
        await _channel.invokeMethod<Map<dynamic, dynamic>>('getActiveSession');
    if (result == null) return null;
    final endsAt = result['endsAt'] as int?;
    if (endsAt == null) return null;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (endsAt <= now) return null;
    return BlockSession.fromMap(result);
  }
}
