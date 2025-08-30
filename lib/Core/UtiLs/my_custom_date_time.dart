import 'package:intl/intl.dart';

class MyCustomDateTime {
  // Date Formatted Method
  static DateTime myCustomDateFormattedMethod({required String time}) {
    var dateTime = DateTime.fromMillisecondsSinceEpoch(int.parse(time));
    return DateTime(dateTime.year, dateTime.month, dateTime.day);
  }

  // Time Formatted Method
  static String myCustomTimeFormattedMethod({required String time}) {
    String t = "";
    var dateTime = DateTime.fromMillisecondsSinceEpoch(int.parse(time));
    t = DateFormat("jm").format(dateTime).toString();
    return t;
  }

  // Date & Time Formatted Method
  static String myCustomDateTimeFormattedMethod({required String time}) {
    String dt = "";
    var dateTime = DateTime.fromMillisecondsSinceEpoch(int.parse(time));
    final today = DateTime.now();
    final yesterday = DateTime.now().add(const Duration(days: -1));
    final t = DateTime(today.year, today.month, today.day);
    final y = DateTime(yesterday.year, yesterday.month, yesterday.day);
    final d = DateTime(dateTime.year, dateTime.month, dateTime.day);
    if (d == t) {
      dt = "Today";
    } else if (d == y) {
      dt = "Yesterday";
    } else if (dateTime.year == today.year) {
      dt = DateFormat.MMMd().format(dateTime).toString();
    } else {
      dt = DateFormat.yMMMd().format(dateTime).toString();
    }
    return dt;
  }
}
