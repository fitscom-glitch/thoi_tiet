import 'package:intl/intl.dart';

class Fmt {
  Fmt._();

  static String hour(DateTime d) => DateFormat('HH:mm').format(d);

  static String hourShort(DateTime d) => '${DateFormat('HH').format(d)}h';

  static String dayDate(DateTime d) => DateFormat('dd/MM').format(d);

  static String weekday(DateTime d) {
    final s = DateFormat('EEEE', 'vi').format(d);
    return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
  }

  static String dayLabel(DateTime d, DateTime today) {
    final diff = DateTime(d.year, d.month, d.day)
        .difference(DateTime(today.year, today.month, today.day))
        .inDays;
    if (diff == 0) return 'Hôm nay';
    if (diff == 1) return 'Ngày mai';
    return weekday(d);
  }

  static String windDirection(double deg) {
    const names = ['B', 'ĐB', 'Đ', 'ĐN', 'N', 'TN', 'T', 'TB'];
    return names[((deg + 22.5) / 45).floor() % 8];
  }
}
