enum BookingTabStatus {
  upcoming('Sắp tới', 'upcoming'),
  completed('Hoàn thành', 'completed'),
  cancelled('Đã hủy', 'cancelled');

  const BookingTabStatus(this.label, this.apiValue);

  final String label;
  final String apiValue;

  static BookingTabStatus fromApiValue(String value) {
    final String normalized = value.trim().toLowerCase();
    for (final BookingTabStatus status in BookingTabStatus.values) {
      if (status.apiValue == normalized) {
        return status;
      }
    }
    return BookingTabStatus.upcoming;
  }
}

enum BookingItemStatus {
  confirmed('Đã xác nhận • Cọc 50%', 'confirmed'),
  pendingDeposit('Chờ thanh toán cọc', 'pending_deposit'),
  completed('Hoàn thành', 'completed'),
  cancelled('Đã hủy', 'cancelled');

  const BookingItemStatus(this.label, this.apiValue);

  final String label;
  final String apiValue;

  static BookingItemStatus fromApiValue(String value) {
    final String normalized = value.trim().toLowerCase();
    for (final BookingItemStatus status in BookingItemStatus.values) {
      if (status.apiValue == normalized) {
        return status;
      }
    }
    return BookingItemStatus.confirmed;
  }
}

class RescheduleSlotOption {
  const RescheduleSlotOption({
    required this.id,
    required this.courtId,
    required this.courtName,
    required this.timeLabel,
    required this.startHour,
    required this.status,
  });

  final String id;
  final String courtId;
  final String courtName;
  final String timeLabel;
  final int startHour;
  final String status;

  bool get isAvailable => status == 'available';

  String get displayLabel => '$courtName • $timeLabel';

  factory RescheduleSlotOption.fromJson(Map<String, dynamic> json) {
    final String timeLabel = json['timeLabel'] as String? ?? '';
    return RescheduleSlotOption(
      id: json['id'] as String? ?? '',
      courtId: json['courtId'] as String? ?? '',
      courtName: json['courtName'] as String? ?? '',
      timeLabel: timeLabel,
      startHour: (json['startHour'] as num?)?.toInt() ??
          (int.tryParse(timeLabel.split(':').first) ?? 0),
      status: (json['status'] as String? ?? '').toLowerCase(),
    );
  }
}

class CancelBookingResult {
  const CancelBookingResult({
    required this.booking,
    required this.policyName,
    required this.refundPercent,
    required this.refundAmount,
    this.hoursBefore = 0,
  });

  final MyBookingItem booking;
  final String policyName;
  final int refundPercent;
  final int refundAmount;
  final double hoursBefore;

  factory CancelBookingResult.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> bookingJson =
        json['booking'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final Map<String, dynamic> refundJson =
        json['refund'] as Map<String, dynamic>? ?? const <String, dynamic>{};

    return CancelBookingResult(
      booking: MyBookingItem.fromJson(bookingJson),
      policyName: refundJson['policyName'] as String? ?? '',
      refundPercent: (refundJson['refundPercent'] as num?)?.toInt() ?? 0,
      refundAmount: (refundJson['refundAmount'] as num?)?.toInt() ?? 0,
      hoursBefore: (refundJson['hoursBefore'] as num?)?.toDouble() ?? 0,
    );
  }
}

class MyBookingItem {
  const MyBookingItem({
    required this.id,
    required this.bookingCode,
    required this.courtName,
    required this.timeLabel,
    required this.address,
    required this.qrPayload,
    required this.tabStatus,
    required this.itemStatus,
    required this.depositAmount,
    required this.totalAmount,
    this.venueId = '',
    this.playDate = '',
    this.slotCount = 1,
  });

  final String id;
  final String bookingCode;
  final String venueId;
  final String courtName;
  final String timeLabel;
  final String playDate;
  final int slotCount;
  final String address;
  final String qrPayload;
  final BookingTabStatus tabStatus;
  final BookingItemStatus itemStatus;
  final int depositAmount;
  final int totalAmount;

  MyBookingItem copyWith({
    String? id,
    String? bookingCode,
    String? venueId,
    String? courtName,
    String? timeLabel,
    String? playDate,
    int? slotCount,
    String? address,
    String? qrPayload,
    BookingTabStatus? tabStatus,
    BookingItemStatus? itemStatus,
    int? depositAmount,
    int? totalAmount,
  }) {
    return MyBookingItem(
      id: id ?? this.id,
      bookingCode: bookingCode ?? this.bookingCode,
      venueId: venueId ?? this.venueId,
      courtName: courtName ?? this.courtName,
      timeLabel: timeLabel ?? this.timeLabel,
      playDate: playDate ?? this.playDate,
      slotCount: slotCount ?? this.slotCount,
      address: address ?? this.address,
      qrPayload: qrPayload ?? this.qrPayload,
      tabStatus: tabStatus ?? this.tabStatus,
      itemStatus: itemStatus ?? this.itemStatus,
      depositAmount: depositAmount ?? this.depositAmount,
      totalAmount: totalAmount ?? this.totalAmount,
    );
  }

  factory MyBookingItem.fromJson(Map<String, dynamic> json) {
    return MyBookingItem(
      id: json['id'] as String? ?? '',
      bookingCode: json['bookingCode'] as String? ?? '',
      venueId: json['venueId'] as String? ?? '',
      courtName: json['courtName'] as String? ?? '',
      timeLabel: json['timeLabel'] as String? ?? '',
      playDate: json['playDate'] as String? ?? '',
      slotCount: (json['slotCount'] as num?)?.toInt() ?? 1,
      address: json['address'] as String? ?? '',
      qrPayload: json['qrPayload'] as String? ?? '',
      tabStatus: BookingTabStatus.fromApiValue(
        json['tabStatus'] as String? ?? '',
      ),
      itemStatus: BookingItemStatus.fromApiValue(
        json['itemStatus'] as String? ?? '',
      ),
      depositAmount: (json['depositAmount'] as num?)?.toInt() ?? 0,
      totalAmount: (json['totalAmount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'bookingCode': bookingCode,
      'venueId': venueId,
      'courtName': courtName,
      'timeLabel': timeLabel,
      'playDate': playDate,
      'slotCount': slotCount,
      'address': address,
      'qrPayload': qrPayload,
      'tabStatus': tabStatus.apiValue,
      'itemStatus': itemStatus.apiValue,
      'depositAmount': depositAmount,
      'totalAmount': totalAmount,
    };
  }
}
