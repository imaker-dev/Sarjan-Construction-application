import 'package:intl/intl.dart';

/// Shared date formatting helpers.
/// - Display format across the UI: `DD/MM/YYYY` (`dd/MM/yyyy`).
/// - API wire format (ISO date-only): `yyyy-MM-dd`.
abstract final class AppDateFormatter {
  static const String displayPattern = 'dd/MM/yyyy';
  static const String displayDateTimePattern = 'dd/MM/yyyy HH:mm';
  static const String apiDatePattern = 'yyyy-MM-dd';

  static final DateFormat _displayFormat = DateFormat(displayPattern);
  static final DateFormat _displayDateTimeFormat =
      DateFormat(displayDateTimePattern);
  static final DateFormat _apiDateFormat = DateFormat(apiDatePattern);

  /// Formats a [DateTime] for display as `DD/MM/YYYY`.
  static String formatDisplay(DateTime? date, {String fallback = '—'}) {
    if (date == null) return fallback;
    return _displayFormat.format(date.toLocal());
  }

  /// Formats a [DateTime] with time for display as `DD/MM/YYYY HH:mm`.
  static String formatDisplayDateTime(DateTime? date, {String fallback = '—'}) {
    if (date == null) return fallback;
    return _displayDateTimeFormat.format(date.toLocal());
  }

  /// Parses an ISO date/datetime string and displays it as `DD/MM/YYYY`.
  static String formatFromIso(String? raw, {String fallback = '—'}) {
    if (raw == null || raw.trim().isEmpty) return fallback;
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return raw;
    return _displayFormat.format(parsed.toLocal());
  }

  /// Parses an ISO datetime string and displays it as `DD/MM/YYYY HH:mm`.
  static String formatDateTimeFromIso(String? raw, {String fallback = '—'}) {
    if (raw == null || raw.trim().isEmpty) return fallback;
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return raw;
    return _displayDateTimeFormat.format(parsed.toLocal());
  }

  /// Formats a [DateTime] as ISO `yyyy-MM-dd` for REST API requests.
  static String formatApiDate(DateTime date) {
    return _apiDateFormat.format(date);
  }
}
