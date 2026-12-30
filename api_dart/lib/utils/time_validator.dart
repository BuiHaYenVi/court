class VietnamTime {
  const VietnamTime._();

  static const Duration utcOffset = Duration(hours: 7);

  static DateTime now({DateTime? clockUtc}) {
    final DateTime baseUtc = (clockUtc ?? DateTime.now()).toUtc();
    return baseUtc.add(utcOffset);
  }

  static DateTime today({DateTime? clockUtc}) {
    final DateTime vnNow = now(clockUtc: clockUtc);
    return DateTime.utc(vnNow.year, vnNow.month, vnNow.day);
  }

  static String formatDateId(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static bool isPastDate(String playDate, {DateTime? clockUtc}) {
    final DateTime? parsed = DateTime.tryParse(playDate.trim());
    if (parsed == null) {
      return false;
    }
    final DateTime target = DateTime.utc(parsed.year, parsed.month, parsed.day);
    return target.isBefore(today(clockUtc: clockUtc));
  }

  static bool isPastSlot(
    String playDate,
    int startHour, {
    DateTime? clockUtc,
  }) {
    final DateTime? parsed = DateTime.tryParse(playDate.trim());
    if (parsed == null) {
      return false;
    }
    final DateTime vnNow = now(clockUtc: clockUtc);
    final DateTime targetDate =
        DateTime.utc(parsed.year, parsed.month, parsed.day);
    final DateTime currentDate =
        DateTime.utc(vnNow.year, vnNow.month, vnNow.day);

    if (targetDate.isBefore(currentDate)) {
      return true;
    }
    if (targetDate.isAfter(currentDate)) {
      return false;
    }
    return startHour <= vnNow.hour;
  }
}
