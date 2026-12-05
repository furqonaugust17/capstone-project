import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

const _locale = 'id_ID';

/// Call once before [formatDate].
Future<void> initFormatters() => initializeDateFormatting(_locale);

/// 11469 becomes "11.469".
String formatNumber(num value) =>
    NumberFormat.decimalPattern(_locale).format(value);

/// 76.94 becomes "76,9%".
String formatPercent(num value) =>
    '${NumberFormat('0.0', _locale).format(value)}%';

/// "28 Juni 2026", optionally followed by the time.
String formatDate(DateTime date, {bool withTime = false}) => DateFormat(
  withTime ? 'd MMMM yyyy, HH:mm' : 'd MMMM yyyy',
  _locale,
).format(date.toLocal());
