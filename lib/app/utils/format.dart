/// Money and dates the way the RTR Room web shows them.
class Fmt {
  static const _kmMonths = [
    'មករា',
    'កុម្ភៈ',
    'មីនា',
    'មេសា',
    'ឧសភា',
    'មិថុនា',
    'កក្កដា',
    'សីហា',
    'កញ្ញា',
    'តុលា',
    'វិច្ឆិកា',
    'ធ្នូ',
  ];
  static const _enMonths = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static String _group(String digits) {
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
      out.write(digits[i]);
    }
    return out.toString();
  }

  /// 604600 -> ៛604,600
  static String riel(num? value) {
    final v = (value ?? 0).round();
    return '${v < 0 ? '-' : ''}៛${_group(v.abs().toString())}';
  }

  /// 147.456 -> $147.46
  static String usd(num? value) {
    final v = (value ?? 0).toDouble();
    final parts = v.abs().toStringAsFixed(2).split('.');
    return '${v < 0 ? '-' : ''}\$${_group(parts[0])}.${parts[1]}';
  }

  /// 7.0 -> 7 , 6.5 -> 6.5
  static String number(num? value) {
    final v = (value ?? 0).toDouble();
    if (v == v.roundToDouble()) return _group(v.round().toString());
    return v.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '');
  }

  static String monthName(int month, String lang) =>
      (lang == 'km' ? _kmMonths : _enMonths)[month - 1];

  /// 2026-11 -> វិច្ឆិកា 2026
  static String period(String? value, String lang) {
    if (value == null || value.length < 7) return value ?? '';
    final month = int.tryParse(value.substring(5, 7)) ?? 1;
    return '${monthName(month, lang)} ${value.substring(0, 4)}';
  }

  /// 2026-07-01 -> 1 កក្កដា 2026
  static String date(String? value, String lang) {
    if (value == null || value.length < 10) return value ?? '-';
    final month = int.tryParse(value.substring(5, 7)) ?? 1;
    final day = int.tryParse(value.substring(8, 10)) ?? 1;
    return '$day ${monthName(month, lang)} ${value.substring(0, 4)}';
  }

  /// DateTime -> 2026-11-21 (for the API)
  static String isoDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
