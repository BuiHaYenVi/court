enum OwnerSlotStatus {
  available('Trống', 'available'),
  holding('Đang giữ', 'holding'),
  bookedOnline('Đã đặt online', 'booked_online'),
  lockedWalkIn('Khóa / Walk-in', 'locked_walk_in');

  const OwnerSlotStatus(this.label, this.apiValue);

  final String label;
  final String apiValue;

  static OwnerSlotStatus fromApiValue(String value) {
    final String normalized = value.trim().toLowerCase();
    for (final OwnerSlotStatus status in OwnerSlotStatus.values) {
      if (status.apiValue == normalized) {
        return status;
      }
    }
    return OwnerSlotStatus.available;
  }
}

enum OwnerLockMode {
  walkIn('Walk-in', 'walk_in'),
  recurring('Cố định', 'recurring');

  const OwnerLockMode(this.label, this.apiValue);

  final String label;
  final String apiValue;
}

class OwnerScheduleSlot {
  const OwnerScheduleSlot({
    required this.id,
    required this.courtName,
    required this.timeLabel,
    required this.status,
    required this.titleLabel,
    this.subtitleLabel,
    this.remainingSeconds,
  });

  final String id;
  final String courtName;
  final String timeLabel;
  final OwnerSlotStatus status;
  final String titleLabel;
  final String? subtitleLabel;
  final int? remainingSeconds;

  String? get displaySubtitle {
    if (status == OwnerSlotStatus.holding && remainingSeconds != null) {
      final int safe = remainingSeconds! < 0 ? 0 : remainingSeconds!;
      final int minutes = safe ~/ 60;
      final int seconds = safe % 60;
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return subtitleLabel;
  }

  OwnerScheduleSlot copyWith({
    String? id,
    String? courtName,
    String? timeLabel,
    OwnerSlotStatus? status,
    String? titleLabel,
    String? subtitleLabel,
    bool clearSubtitle = false,
    int? remainingSeconds,
    bool clearRemainingSeconds = false,
  }) {
    return OwnerScheduleSlot(
      id: id ?? this.id,
      courtName: courtName ?? this.courtName,
      timeLabel: timeLabel ?? this.timeLabel,
      status: status ?? this.status,
      titleLabel: titleLabel ?? this.titleLabel,
      subtitleLabel:
          clearSubtitle ? null : (subtitleLabel ?? this.subtitleLabel),
      remainingSeconds: clearRemainingSeconds
          ? null
          : (remainingSeconds ?? this.remainingSeconds),
    );
  }

  factory OwnerScheduleSlot.fromJson(Map<String, dynamic> json) {
    final String courtName = json['courtName'] as String? ?? '';
    final String timeLabel = json['timeLabel'] as String? ?? '';
    return OwnerScheduleSlot(
      id: json['id'] as String? ?? '${courtName}_$timeLabel',
      courtName: courtName,
      timeLabel: timeLabel,
      status: OwnerSlotStatus.fromApiValue(json['status'] as String? ?? ''),
      titleLabel: json['titleLabel'] as String? ?? 'Trống',
      subtitleLabel: json['subtitleLabel'] as String?,
      remainingSeconds: (json['remainingSeconds'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'courtName': courtName,
      'timeLabel': timeLabel,
      'status': status.apiValue,
      'titleLabel': titleLabel,
      'subtitleLabel': subtitleLabel,
      'remainingSeconds': remainingSeconds,
    };
  }
}

class OwnerDaySchedule {
  const OwnerDaySchedule({
    required this.venueName,
    required this.date,
    required this.timeRangeLabel,
    required this.totalSessionsToday,
    required this.slots,
  });

  final String venueName;
  final DateTime date;
  final String timeRangeLabel;
  final int totalSessionsToday;
  final List<OwnerScheduleSlot> slots;

  int get availableCount => slots
      .where((OwnerScheduleSlot slot) => slot.status == OwnerSlotStatus.available)
      .length;

  OwnerDaySchedule copyWith({
    String? venueName,
    DateTime? date,
    String? timeRangeLabel,
    int? totalSessionsToday,
    List<OwnerScheduleSlot>? slots,
  }) {
    return OwnerDaySchedule(
      venueName: venueName ?? this.venueName,
      date: date ?? this.date,
      timeRangeLabel: timeRangeLabel ?? this.timeRangeLabel,
      totalSessionsToday: totalSessionsToday ?? this.totalSessionsToday,
      slots: slots ?? this.slots,
    );
  }
}
