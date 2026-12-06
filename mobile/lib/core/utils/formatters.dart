import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final NumberFormat _pkrFormatter = NumberFormat('#,##0', 'en_US');
  static final DateFormat _shortDate = DateFormat('d MMM yyyy');
  static final DateFormat _dayMonth = DateFormat('d MMM');

  static String pkr(num amount) {
    return 'PKR ${_pkrFormatter.format(amount.round())}';
  }

  static String date(DateTime value) {
    return _shortDate.format(value);
  }

  static String dateRange(DateTime start, DateTime end) {
    if (start.year == end.year) {
      return '${_dayMonth.format(start)} – ${_shortDate.format(end)}';
    }
    return '${_shortDate.format(start)} – ${_shortDate.format(end)}';
  }
}
