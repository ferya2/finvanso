class EconomicEvent {
  final String id;
  final String title;
  final String country;
  final String countryCode;
  final DateTime date;
  final String impact; // 'high', 'medium', 'low'
  final String? actual;
  final String? forecast;
  final String? previous;
  final String category;

  EconomicEvent({
    required this.id,
    required this.title,
    required this.country,
    required this.countryCode,
    required this.date,
    required this.impact,
    this.actual,
    this.forecast,
    this.previous,
    required this.category,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'country': country,
      'countryCode': countryCode,
      'date': date.toIso8601String(),
      'impact': impact,
      'actual': actual,
      'forecast': forecast,
      'previous': previous,
      'category': category,
    };
  }

  factory EconomicEvent.fromJson(Map<String, dynamic> json) {
    return EconomicEvent(
      id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: json['event'] ?? json['title'] ?? 'Unknown Event',
      country: json['country'] ?? 'Unknown',
      countryCode: json['countryCode'] ?? json['country_code'] ?? 'XX',
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      impact: json['impact']?.toString().toLowerCase() ?? 'low',
      actual: json['actual']?.toString(),
      forecast: json['forecast']?.toString(),
      previous: json['previous']?.toString(),
      category: json['category'] ?? 'Economic',
    );
  }

  String get impactLevel {
    switch (impact.toLowerCase()) {
      case 'high':
      case '3':
        return 'Tinggi';
      case 'medium':
      case '2':
        return 'Sedang';
      default:
        return 'Rendah';
    }
  }

  String get countryFlag {
    // Convert country code to flag emoji
    if (countryCode.length != 2) return '🌍';
    final int firstLetter = countryCode.codeUnitAt(0) - 0x41 + 0x1F1E6;
    final int secondLetter = countryCode.codeUnitAt(1) - 0x41 + 0x1F1E6;
    return String.fromCharCodes([firstLetter, secondLetter]);
  }
}
