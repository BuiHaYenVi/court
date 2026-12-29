enum OwnerBookingStatus {
  all('Tất cả', 'all'),
  pendingDeposit('Chờ cọc', 'pending_deposit'),
  confirmed('Đã xác nhận', 'confirmed'),
  checkedIn('Đã nhận sân', 'checked_in'),
  cancelled('Đã hủy / No-show', 'cancelled');

  const OwnerBookingStatus(this.label, this.apiValue);

  final String label;
  final String apiValue;

  static OwnerBookingStatus fromApiValue(String value) {
    final String normalized = value.trim().toLowerCase();
    for (final OwnerBookingStatus status in OwnerBookingStatus.values) {
      if (status.apiValue == normalized) {
        return status;
      }
    }
    return OwnerBookingStatus.confirmed;
  }
}

class OwnerBookingItem {
  const OwnerBookingItem({
    required this.id,
    required this.bookingCode,
    required this.customerName,
    required this.customerPhone,
    required this.courtAndTimeLabel,
    required this.dateAndDepositLabel,
    required this.totalAmount,
    required this.depositAmount,
    required this.statusBadgeLabel,
    required this.status,
    this.remainingSeconds,
  });

  final String id;
  final String bookingCode;
  final String customerName;
  final String customerPhone;
  final String courtAndTimeLabel;
  final String dateAndDepositLabel;
  final int totalAmount;
  final int depositAmount;
  final String statusBadgeLabel;
  final OwnerBookingStatus status;
  final int? remainingSeconds;

  bool get canTakeAction =>
      status == OwnerBookingStatus.confirmed ||
      status == OwnerBookingStatus.pendingDeposit;

  String get displayStatusBadge {
    if (status == OwnerBookingStatus.pendingDeposit &&
        remainingSeconds != null) {
      final int safe = remainingSeconds! < 0 ? 0 : remainingSeconds!;
      final int minutes = safe ~/ 60;
      final int seconds = safe % 60;
      final String formatted =
          '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
      return '$statusBadgeLabel • $formatted';
    }
    return statusBadgeLabel;
  }

  OwnerBookingItem copyWith({
    String? id,
    String? bookingCode,
    String? customerName,
    String? customerPhone,
    String? courtAndTimeLabel,
    String? dateAndDepositLabel,
    int? totalAmount,
    int? depositAmount,
    String? statusBadgeLabel,
    OwnerBookingStatus? status,
    int? remainingSeconds,
    bool clearRemainingSeconds = false,
  }) {
    return OwnerBookingItem(
      id: id ?? this.id,
      bookingCode: bookingCode ?? this.bookingCode,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      courtAndTimeLabel: courtAndTimeLabel ?? this.courtAndTimeLabel,
      dateAndDepositLabel: dateAndDepositLabel ?? this.dateAndDepositLabel,
      totalAmount: totalAmount ?? this.totalAmount,
      depositAmount: depositAmount ?? this.depositAmount,
      statusBadgeLabel: statusBadgeLabel ?? this.statusBadgeLabel,
      status: status ?? this.status,
      remainingSeconds: clearRemainingSeconds
          ? null
          : (remainingSeconds ?? this.remainingSeconds),
    );
  }

  factory OwnerBookingItem.fromJson(Map<String, dynamic> json) {
    return OwnerBookingItem(
      id: json['id'] as String? ?? '',
      bookingCode: json['bookingCode'] as String? ?? '',
      customerName: json['customerName'] as String? ?? '',
      customerPhone: json['customerPhone'] as String? ?? '',
      courtAndTimeLabel: json['courtAndTimeLabel'] as String? ?? '',
      dateAndDepositLabel: json['dateAndDepositLabel'] as String? ?? '',
      totalAmount: (json['totalAmount'] as num?)?.toInt() ?? 0,
      depositAmount: (json['depositAmount'] as num?)?.toInt() ?? 0,
      statusBadgeLabel: json['statusBadgeLabel'] as String? ?? '',
      status: OwnerBookingStatus.fromApiValue(json['status'] as String? ?? ''),
      remainingSeconds: (json['remainingSeconds'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'bookingCode': bookingCode,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'courtAndTimeLabel': courtAndTimeLabel,
      'dateAndDepositLabel': dateAndDepositLabel,
      'totalAmount': totalAmount,
      'depositAmount': depositAmount,
      'statusBadgeLabel': statusBadgeLabel,
      'status': status.apiValue,
      'remainingSeconds': remainingSeconds,
    };
  }
}
