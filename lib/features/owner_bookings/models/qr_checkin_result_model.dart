class QrCheckinResultModel {
  const QrCheckinResultModel({
    required this.bookingId,
    required this.bookingCode,
    required this.customerName,
    required this.courtAndTimeLabel,
    required this.depositNote,
    required this.remainingAmount,
    this.isCheckedIn = false,
  });

  final String bookingId;
  final String bookingCode;
  final String customerName;
  final String courtAndTimeLabel;
  final String depositNote;
  final int remainingAmount;
  final bool isCheckedIn;

  QrCheckinResultModel copyWith({
    String? bookingId,
    String? bookingCode,
    String? customerName,
    String? courtAndTimeLabel,
    String? depositNote,
    int? remainingAmount,
    bool? isCheckedIn,
  }) {
    return QrCheckinResultModel(
      bookingId: bookingId ?? this.bookingId,
      bookingCode: bookingCode ?? this.bookingCode,
      customerName: customerName ?? this.customerName,
      courtAndTimeLabel: courtAndTimeLabel ?? this.courtAndTimeLabel,
      depositNote: depositNote ?? this.depositNote,
      remainingAmount: remainingAmount ?? this.remainingAmount,
      isCheckedIn: isCheckedIn ?? this.isCheckedIn,
    );
  }

  factory QrCheckinResultModel.fromJson(Map<String, dynamic> json) {
    return QrCheckinResultModel(
      bookingId: json['bookingId'] as String? ?? '',
      bookingCode: json['bookingCode'] as String? ?? '',
      customerName: json['customerName'] as String? ?? '',
      courtAndTimeLabel: json['courtAndTimeLabel'] as String? ?? '',
      depositNote: json['depositNote'] as String? ?? '',
      remainingAmount: (json['remainingAmount'] as num?)?.toInt() ?? 0,
      isCheckedIn: json['isCheckedIn'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'bookingId': bookingId,
      'bookingCode': bookingCode,
      'customerName': customerName,
      'courtAndTimeLabel': courtAndTimeLabel,
      'depositNote': depositNote,
      'remainingAmount': remainingAmount,
      'isCheckedIn': isCheckedIn,
    };
  }
}
