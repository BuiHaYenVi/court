class QrCheckinResultModel {
  const QrCheckinResultModel({
    required this.bookingId,
    required this.bookingCode,
    required this.venueName,
    required this.customerName,
    required this.totalAmount,
    required this.depositAmount,
    required this.remainingAmount,
    required this.status,
    this.checkedInAt,
  });

  final String bookingId;
  final String bookingCode;
  final String venueName;
  final String customerName;
  final int totalAmount;
  final int depositAmount;
  final int remainingAmount;
  final String status;
  final String? checkedInAt;

  bool get isCheckedIn => status == 'checked_in';

  factory QrCheckinResultModel.fromJson(Map<String, dynamic> json) {
    return QrCheckinResultModel(
      bookingId: json['bookingId'] as String? ?? '',
      bookingCode: json['bookingCode'] as String? ?? '',
      venueName: json['venueName'] as String? ?? '',
      customerName: json['customerName'] as String? ?? '',
      totalAmount: (json['totalAmount'] as num?)?.toInt() ?? 0,
      depositAmount: (json['depositAmount'] as num?)?.toInt() ?? 0,
      remainingAmount: (json['remainingAmount'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'checked_in',
      checkedInAt: json['checkedInAt'] as String?,
    );
  }
}
