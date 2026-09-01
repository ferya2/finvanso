import 'dart:convert';
import 'dart:typed_data';

class InstalledApp {
  final String packageName;
  final String appName;
  final Uint8List? icon;
  final bool isSystemApp;

  const InstalledApp({
    required this.packageName,
    required this.appName,
    this.icon,
    this.isSystemApp = false,
  });

  factory InstalledApp.fromMap(Map<dynamic, dynamic> map) {
    return InstalledApp(
      packageName: map['packageName'] as String,
      appName: map['appName'] as String? ?? map['packageName'] as String,
      icon: map['icon'] as Uint8List?,
      isSystemApp: map['isSystemApp'] as bool? ?? false,
    );
  }
}

class BlockSession {
  final List<String> packages;
  final DateTime startsAt;
  final DateTime endsAt;

  const BlockSession({
    required this.packages,
    required this.startsAt,
    required this.endsAt,
  });

  bool get isActive => DateTime.now().isBefore(endsAt);

  Duration get remaining {
    final diff = endsAt.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  Map<String, dynamic> toMap() => {
        'packages': packages,
        'startsAt': startsAt.millisecondsSinceEpoch,
        'endsAt': endsAt.millisecondsSinceEpoch,
      };

  factory BlockSession.fromMap(Map<dynamic, dynamic> map) {
    return BlockSession(
      packages: List<String>.from(map['packages'] as List),
      startsAt: DateTime.fromMillisecondsSinceEpoch(map['startsAt'] as int),
      endsAt: DateTime.fromMillisecondsSinceEpoch(map['endsAt'] as int),
    );
  }

  String toJson() => jsonEncode(toMap());

  factory BlockSession.fromJson(String source) =>
      BlockSession.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
