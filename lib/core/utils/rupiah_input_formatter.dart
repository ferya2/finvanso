import 'package:flutter/services.dart';

/// Formats integer input with Indonesian thousand separators (dots) as the
/// user types, e.g. "500000" -> "500.000". Supports an optional leading "-"
/// for negative amounts (e.g. realized loss).
class RupiahInputFormatter extends TextInputFormatter {
  final bool allowNegative;

  RupiahInputFormatter({this.allowNegative = false});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text;
    if (raw.isEmpty) return newValue;

    final negative = allowNegative && raw.trimLeft().startsWith('-');
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.isEmpty) {
      // Allow a lone "-" while typing a negative number.
      if (negative) {
        return const TextEditingValue(
          text: '-',
          selection: TextSelection.collapsed(offset: 1),
        );
      }
      return const TextEditingValue(text: '');
    }

    final grouped = _group(digits);
    final formatted = negative ? '-$grouped' : grouped;

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  static String _group(String digits) {
    final buffer = StringBuffer();
    final len = digits.length;
    for (var i = 0; i < len; i++) {
      if (i > 0 && (len - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}

/// Parses a formatted Rupiah string ("Rp1.250.000", "-500.000") into a double.
double? parseRupiah(String text) {
  if (text.trim().isEmpty) return null;
  final negative = text.contains('-');
  final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return null;
  final value = double.tryParse(digits);
  if (value == null) return null;
  return negative ? -value : value;
}

/// Formats a number into "1.250.000" (no currency symbol, dot grouping).
String formatRupiahPlain(num value) {
  final negative = value < 0;
  final digits = value.abs().toStringAsFixed(0);
  final grouped = RupiahInputFormatter._group(digits);
  return negative ? '-$grouped' : grouped;
}
