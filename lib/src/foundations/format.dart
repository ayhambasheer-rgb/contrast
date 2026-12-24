import 'package:flutter/material.dart';

/// Formatting helpers for data display: numbers, counts, currency, dates
/// and bidirectional text. Dependency-free; dates use the app's
/// [MaterialLocalizations], so they follow the active locale.
///
/// Use for: every number, price, count and date shown to people, so the
/// whole product formats data one way. Don't use for: values sent to a
/// server (format for people, not machines).
abstract final class ContrastFormat {
  /// First strong isolate (U+2068). Starts a bidi-isolated run.
  static const String fsi = '\u2068';

  /// Pop directional isolate (U+2069). Ends a bidi-isolated run.
  static const String pdi = '\u2069';

  /// Wraps [text] in a first-strong isolate, so a phone number, code,
  /// username or Latin product name inside right-to-left text (or the
  /// reverse) keeps its own order and does not reorder its neighbours.
  static String isolate(String text) => '$fsi$text$pdi';

  /// [value] with thousands grouping: `1234567.5` → `1,234,567.5`.
  /// [decimals] fixes the fraction digits; [separator] and [decimalMark]
  /// follow the locale (e.g. `.` and `,` for German).
  static String number(
    num value, {
    int? decimals,
    String separator = ',',
    String decimalMark = '.',
  }) {
    final negative = value < 0;
    final abs = value.abs();
    final fixed = decimals == null
        ? abs.toString()
        : abs.toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final whole = parts.first;
    final buf = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) buf.write(separator);
      buf.write(whole[i]);
    }
    final frac = parts.length > 1 && parts[1] != '0'
        ? '$decimalMark${parts[1]}'
        : '';
    return '${negative ? '−' : ''}$buf$frac';
  }

  /// A price: `currency(1299.5, 'USD')` → `USD 1,299.50`. The code (or
  /// [symbol]) goes before the amount unless [symbolAfter]. Code and amount
  /// are bidi-isolated together, so they stay one unit, in order, inside
  /// right-to-left text.
  static String currency(
    num amount,
    String code, {
    String? symbol,
    bool symbolAfter = false,
    int decimals = 2,
  }) {
    final n = number(amount, decimals: decimals);
    final s = symbol ?? code;
    return isolate(symbolAfter ? '$n $s' : '$s $n');
  }

  /// A compact count: 950 → `950`, 1200 → `1.2K`, 3400000 → `3.4M`.
  /// Use for badges and social counts; show the exact number on detail.
  static String compact(num value) {
    final abs = value.abs();
    String f(double v, String suffix) {
      final s = v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
      return '${s.endsWith('.0') ? s.substring(0, s.length - 2) : s}$suffix';
    }

    final sign = value < 0 ? '−' : '';
    if (abs >= 1e9) return '$sign${f(abs / 1e9, 'B')}';
    if (abs >= 1e6) return '$sign${f(abs / 1e6, 'M')}';
    if (abs >= 1e3) return '$sign${f(abs / 1e3, 'K')}';
    return '$sign${abs.toInt()}';
  }

  /// A badge count capped at [max]: 7 → `7`, 120 → `99+`.
  static String badgeCount(int value, {int max = 99}) =>
      value > max ? '$max+' : '$value';

  /// [value] as a percentage: 0.425 → `43%`.
  static String percent(double value, {int decimals = 0}) =>
      '${(value * 100).toStringAsFixed(decimals)}%';

  /// A no-break space (U+00A0). Dates, times and number + unit pairs use
  /// it so they never break across lines ("Jan 5, 2027" stays whole).
  static const String nbsp = '\u00A0';

  /// [text] with every ordinary space replaced by [nbsp].
  static String keepTogether(String text) => text.replaceAll(' ', nbsp);

  /// A medium date in the app's locale, e.g. `Jan 5, 2027`, with no-break
  /// spaces so it never wraps mid-date.
  static String date(BuildContext context, DateTime value) =>
      keepTogether(MaterialLocalizations.of(context).formatMediumDate(value));

  /// A full date in the app's locale, e.g. `Tuesday, January 5, 2027`, with
  /// no-break spaces.
  static String longDate(BuildContext context, DateTime value) =>
      keepTogether(MaterialLocalizations.of(context).formatFullDate(value));

  /// A time of day in the app's locale and 12/24h preference, with a
  /// no-break space before AM/PM.
  static String time(BuildContext context, DateTime value) => keepTogether(
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(value),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    ),
  );

  /// An unambiguous machine-and-human date, `2027-01-05`, for tables.
  static String isoDate(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';

  /// A relative time in English: `just now`, `5 min ago`, `3 h ago`,
  /// `2 d ago`, then the medium date. Localise the words in your product.
  static String relative(
    BuildContext context,
    DateTime value, {
    DateTime? now,
  }) {
    final diff = (now ?? DateTime.now()).difference(value);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    if (diff.inDays < 7) return '${diff.inDays} d ago';
    return date(context, value);
  }

  /// A plural phrase: `plural(1, 'item')` → `1 item`, `plural(3, 'item')`
  /// → `3 items`. English only; use your localisation tool for others.
  static String plural(int count, String singular, {String? pluralForm}) =>
      '${number(count)} ${count == 1 ? singular : (pluralForm ?? '${singular}s')}';
}
