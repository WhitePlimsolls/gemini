extension FKEXDateTime on DateTime {
  //---------------- 类方法 ----------------------------------------
  static DateTime fromSecondsSinceEpoch(int? seconds) {
    return DateTime.fromMillisecondsSinceEpoch((seconds ?? 0) * 1000);
  }

  //------------- 实例方法 ----------
  static const List<String> _monthAbbr = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];

  String monthEnAbbr() {
    return _monthAbbr[month - 1];
  }

  bool isToday() {
    return isSameDay(DateTime.now());
  }

  bool isSameYear() {
    return year == DateTime.now().year;
  }

  bool isSameDay(DateTime time) {
    return year == time.year && month == time.month && day == time.day;
  }
}
