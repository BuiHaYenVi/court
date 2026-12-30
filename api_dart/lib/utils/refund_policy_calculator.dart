class RefundCalculation {
  const RefundCalculation({
    required this.policyCode,
    required this.policyName,
    required this.hoursBefore,
    required this.refundPercent,
    required this.refundAmount,
    required this.allowReschedule,
  });

  final String policyCode;
  final String policyName;
  final double hoursBefore;
  final int refundPercent;
  final int refundAmount;
  final bool allowReschedule;
}

RefundCalculation calculateRefundTier({
  required double hoursBefore,
  required int depositAmount,
  required bool isConfirmed,
}) {
  final String code;
  final String name;
  final int percent;
  final bool allowReschedule;

  if (hoursBefore >= 48) {
    code = 'REFUND_48H_PLUS';
    name = 'Hủy trước 48 giờ trở lên';
    percent = 100;
    allowReschedule = true;
  } else if (hoursBefore >= 24) {
    code = 'REFUND_24_48H';
    name = 'Hủy trước 24 đến dưới 48 giờ';
    percent = 70;
    allowReschedule = true;
  } else if (hoursBefore >= 12) {
    code = 'REFUND_12_24H';
    name = 'Hủy trước 12 đến dưới 24 giờ';
    percent = 50;
    allowReschedule = true;
  } else if (hoursBefore >= 6) {
    code = 'REFUND_6_12H';
    name = 'Hủy trước 6 đến dưới 12 giờ';
    percent = 30;
    allowReschedule = false;
  } else {
    code = 'REFUND_UNDER_6H';
    name = 'Hủy dưới 6 giờ hoặc no-show';
    percent = 0;
    allowReschedule = false;
  }

  final int refundAmount =
      isConfirmed && depositAmount > 0 ? (depositAmount * percent / 100).round() : 0;

  return RefundCalculation(
    policyCode: code,
    policyName: name,
    hoursBefore: hoursBefore,
    refundPercent: isConfirmed ? percent : 0,
    refundAmount: refundAmount,
    allowReschedule: allowReschedule,
  );
}

DateTime computeSlotStartUtc({
  required String playDate,
  required int startHour,
  int timezoneOffsetHours = 7,
}) {
  final DateTime date = DateTime.parse(playDate);
  final DateTime localStart =
      DateTime.utc(date.year, date.month, date.day, startHour);
  return localStart.subtract(Duration(hours: timezoneOffsetHours));
}
