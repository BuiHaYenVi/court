class OwnerVenueOption {
  const OwnerVenueOption({
    required this.id,
    required this.name,
    this.slug = '',
    this.sportType = '',
  });

  final String id;
  final String name;
  final String slug;
  final String sportType;

  factory OwnerVenueOption.fromJson(Map<String, dynamic> json) {
    return OwnerVenueOption(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      sportType: json['sportType'] as String? ?? '',
    );
  }
}

enum OwnerSlotStatus {
  available('Trống', 'available'),
  holding('Đang giữ', 'holding'),
  confirmed('Đã xác nhận', 'confirmed'),
  checkedIn('Đã check-in', 'checked_in'),
  blocked('Đã khóa', 'blocked');

  const OwnerSlotStatus(this.label, this.apiValue);

  final String label;
  final String apiValue;

  static OwnerSlotStatus fromApiValue(String value) {
    final String normalized = value.trim().toLowerCase();
    return switch (normalized) {
      'holding' || 'held' => OwnerSlotStatus.holding,
      'confirmed' || 'booked_online' => OwnerSlotStatus.confirmed,
      'checked_in' => OwnerSlotStatus.checkedIn,
      'blocked' || 'locked_walk_in' => OwnerSlotStatus.blocked,
      _ => OwnerSlotStatus.available,
    };
  }
}

class OwnerScheduleSlot {
  const OwnerScheduleSlot({
    required this.id,
    required this.courtId,
    required this.courtName,
    required this.timeLabel,
    required this.startHour,
    required this.status,
    this.bookingId,
    this.bookingCode,
    this.bookingStatus,
    this.customerName,
    this.customerPhone,
    this.blockId,
    this.reason,
    this.remainingSeconds,
  });

  final String id;
  final String courtId;
  final String courtName;
  final String timeLabel;
  final int startHour;
  final OwnerSlotStatus status;
  final String? bookingId;
  final String? bookingCode;
  final String? bookingStatus;
  final String? customerName;
  final String? customerPhone;
  final String? blockId;
  final String? reason;
  final int? remainingSeconds;

  String get titleLabel => status.label;

  String? get displaySubtitle {
    if (status == OwnerSlotStatus.holding && remainingSeconds != null) {
      final int safe = remainingSeconds! < 0 ? 0 : remainingSeconds!;
      final int minutes = safe ~/ 60;
      final int seconds = safe % 60;
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    if (status == OwnerSlotStatus.blocked) {
      return reason;
    }
    if (customerName != null && customerName!.trim().isNotEmpty) {
      return customerName;
    }
    return bookingCode;
  }

  OwnerScheduleSlot copyWith({
    int? remainingSeconds,
  }) {
    return OwnerScheduleSlot(
      id: id,
      courtId: courtId,
      courtName: courtName,
      timeLabel: timeLabel,
      startHour: startHour,
      status: status,
      bookingId: bookingId,
      bookingCode: bookingCode,
      bookingStatus: bookingStatus,
      customerName: customerName,
      customerPhone: customerPhone,
      blockId: blockId,
      reason: reason,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
    );
  }

  factory OwnerScheduleSlot.fromJson(Map<String, dynamic> json) {
    final String timeLabel = json['timeLabel'] as String? ?? '';
    return OwnerScheduleSlot(
      id: json['id'] as String? ?? '',
      courtId: json['courtId'] as String? ?? '',
      courtName: json['courtName'] as String? ?? '',
      timeLabel: timeLabel,
      startHour: (json['startHour'] as num?)?.toInt() ??
          (int.tryParse(timeLabel.split(':').first) ?? 0),
      status: OwnerSlotStatus.fromApiValue(json['status'] as String? ?? ''),
      bookingId: json['bookingId'] as String?,
      bookingCode: json['bookingCode'] as String?,
      bookingStatus: json['bookingStatus'] as String?,
      customerName: json['customerName'] as String?,
      customerPhone: json['customerPhone'] as String?,
      blockId: json['blockId'] as String?,
      reason: json['reason'] as String?,
      remainingSeconds: (json['remainingSeconds'] as num?)?.toInt(),
    );
  }
}

class OwnerDaySchedule {
  const OwnerDaySchedule({
    required this.venueId,
    required this.venueName,
    required this.date,
    required this.timeRangeLabel,
    required this.totalSessionsToday,
    required this.slots,
  });

  final String venueId;
  final String venueName;
  final DateTime date;
  final String timeRangeLabel;
  final int totalSessionsToday;
  final List<OwnerScheduleSlot> slots;

  int get availableCount => slots
      .where(
        (OwnerScheduleSlot slot) => slot.status == OwnerSlotStatus.available,
      )
      .length;

  OwnerDaySchedule copyWith({
    List<OwnerScheduleSlot>? slots,
  }) {
    return OwnerDaySchedule(
      venueId: venueId,
      venueName: venueName,
      date: date,
      timeRangeLabel: timeRangeLabel,
      totalSessionsToday: totalSessionsToday,
      slots: slots ?? this.slots,
    );
  }

  factory OwnerDaySchedule.fromJson(Map<String, dynamic> json) {
    final String rawDate = json['date'] as String? ?? '';
    final DateTime parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    final List<Object?> rawSlots =
        json['slots'] as List<Object?>? ?? const <Object?>[];

    return OwnerDaySchedule(
      venueId: json['venueId'] as String? ?? '',
      venueName: json['venueName'] as String? ?? '',
      date: parsedDate,
      timeRangeLabel: json['timeRangeLabel'] as String? ?? '',
      totalSessionsToday: (json['totalSessionsToday'] as num?)?.toInt() ?? 0,
      slots: rawSlots
          .whereType<Map<String, dynamic>>()
          .map(OwnerScheduleSlot.fromJson)
          .toList(growable: false),
    );
  }
}
