enum OwnerBookingStatus {
  all('Tất cả', 'all'),
  confirmed('Đã xác nhận', 'confirmed'),
  checkedIn('Đã check-in', 'checked_in'),
  cancelled('Đã hủy', 'cancelled'),
  expired('Hết hạn', 'expired'),
  holding('Đang giữ', 'holding');

  const OwnerBookingStatus(this.label, this.apiValue);

  final String label;
  final String apiValue;

  static OwnerBookingStatus fromApiValue(String value) {
    final String normalized = value.trim().toLowerCase();
    return switch (normalized) {
      'confirmed' => OwnerBookingStatus.confirmed,
      'checked_in' => OwnerBookingStatus.checkedIn,
      'cancelled' => OwnerBookingStatus.cancelled,
      'expired' => OwnerBookingStatus.expired,
      'holding' || 'held' || 'pending_deposit' => OwnerBookingStatus.holding,
      _ => OwnerBookingStatus.confirmed,
    };
  }
}

class OwnerBookingItem {
  const OwnerBookingItem({
    required this.id,
    required this.bookingCode,
    required this.customerName,
    required this.customerPhone,
    required this.playDate,
    required this.courtAndTimeLabel,
    required this.totalAmount,
    required this.depositAmount,
    required this.qrPayload,
    required this.status,
    this.remainingSeconds,
  });

  final String id;
  final String bookingCode;
  final String customerName;
  final String customerPhone;
  final String playDate;
  final String courtAndTimeLabel;
  final int totalAmount;
  final int depositAmount;
  final String qrPayload;
  final OwnerBookingStatus status;
  final int? remainingSeconds;

  bool get canCheckIn => status == OwnerBookingStatus.confirmed;

  String get statusBadgeLabel => status.label;

  OwnerBookingItem copyWith({
    OwnerBookingStatus? status,
  }) {
    return OwnerBookingItem(
      id: id,
      bookingCode: bookingCode,
      customerName: customerName,
      customerPhone: customerPhone,
      playDate: playDate,
      courtAndTimeLabel: courtAndTimeLabel,
      totalAmount: totalAmount,
      depositAmount: depositAmount,
      qrPayload: qrPayload,
      status: status ?? this.status,
      remainingSeconds: remainingSeconds,
    );
  }

  factory OwnerBookingItem.fromJson(Map<String, dynamic> json) {
    return OwnerBookingItem(
      id: json['id'] as String? ?? '',
      bookingCode: json['bookingCode'] as String? ?? '',
      customerName: json['customerName'] as String? ?? '',
      customerPhone: json['customerPhone'] as String? ?? '',
      playDate: json['playDate'] as String? ?? '',
      courtAndTimeLabel: json['courtAndTimeLabel'] as String? ?? '',
      totalAmount: (json['totalAmount'] as num?)?.toInt() ?? 0,
      depositAmount: (json['depositAmount'] as num?)?.toInt() ?? 0,
      qrPayload: json['qrPayload'] as String? ?? '',
      status: OwnerBookingStatus.fromApiValue(json['status'] as String? ?? ''),
      remainingSeconds: (json['remainingSeconds'] as num?)?.toInt(),
    );
  }
}
