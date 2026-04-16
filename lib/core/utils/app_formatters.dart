import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy • HH:mm');
  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _timeFormat = DateFormat('HH:mm');

  static String dateTime(DateTime value) => _dateTimeFormat.format(value.toLocal());
  static String date(DateTime value) => _dateFormat.format(value.toLocal());
  static String time(DateTime value) => _timeFormat.format(value.toLocal());
  static String eventRange(DateTime start, DateTime end) {
    return '${date(start)} • ${time(start)} - ${time(end)}';
  }
}
