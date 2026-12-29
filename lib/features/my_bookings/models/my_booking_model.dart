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
  });

  final String id;
  final String bookingCode;
  final String courtName;
  final String timeLabel;
  final String address;
  final String qrPayload;
  final BookingTabStatus tabStatus;
  final BookingItemStatus itemStatus;
  final int depositAmount;
  final int totalAmount;

  MyBookingItem copyWith({
    String? id,
    String? bookingCode,
    String? courtName,
    String? timeLabel,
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
      courtName: courtName ?? this.courtName,
      timeLabel: timeLabel ?? this.timeLabel,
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
      courtName: json['courtName'] as String? ?? '',
      timeLabel: json['timeLabel'] as String? ?? '',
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
      'courtName': courtName,
      'timeLabel': timeLabel,
      'address': address,
      'qrPayload': qrPayload,
      'tabStatus': tabStatus.apiValue,
      'itemStatus': itemStatus.apiValue,
      'depositAmount': depositAmount,
      'totalAmount': totalAmount,
    };
  }
}
