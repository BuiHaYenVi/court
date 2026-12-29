class HourlyOccupancyItem {
  const HourlyOccupancyItem({
    required this.timeLabel,
    required this.occupancyPercent,
    required this.isPeakHour,
  });

  final String timeLabel;
  final int occupancyPercent;
  final bool isPeakHour;

  factory HourlyOccupancyItem.fromJson(Map<String, dynamic> json) {
    return HourlyOccupancyItem(
      timeLabel: json['timeLabel'] as String? ?? '',
      occupancyPercent: (json['occupancyPercent'] as num?)?.toInt() ?? 0,
      isPeakHour: json['isPeakHour'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'timeLabel': timeLabel,
      'occupancyPercent': occupancyPercent,
      'isPeakHour': isPeakHour,
    };
  }
}

class OwnerDashboardStats {
  const OwnerDashboardStats({
    required this.venueName,
    required this.todayRevenue,
    required this.revenueGrowthLabel,
    required this.collectedDeposit,
    required this.totalBookings,
    required this.courtCapacityLabel,
    required this.cancelledOrNoShow,
    required this.cancelRateLabel,
    required this.hourlyOccupancy,
  });

  final String venueName;
  final int todayRevenue;
  final String revenueGrowthLabel;
  final int collectedDeposit;
  final int totalBookings;
  final String courtCapacityLabel;
  final int cancelledOrNoShow;
  final String cancelRateLabel;
  final List<HourlyOccupancyItem> hourlyOccupancy;

  factory OwnerDashboardStats.fromJson(Map<String, dynamic> json) {
    final List<Object?> rawHourly =
        json['hourlyOccupancy'] as List<Object?>? ?? const <Object?>[];
    return OwnerDashboardStats(
      venueName: json['venueName'] as String? ?? '',
      todayRevenue: (json['todayRevenue'] as num?)?.toInt() ?? 0,
      revenueGrowthLabel: json['revenueGrowthLabel'] as String? ?? '',
      collectedDeposit: (json['collectedDeposit'] as num?)?.toInt() ?? 0,
      totalBookings: (json['totalBookings'] as num?)?.toInt() ?? 0,
      courtCapacityLabel: json['courtCapacityLabel'] as String? ?? '',
      cancelledOrNoShow: (json['cancelledOrNoShow'] as num?)?.toInt() ?? 0,
      cancelRateLabel: json['cancelRateLabel'] as String? ?? '',
      hourlyOccupancy: rawHourly
          .whereType<Map<String, dynamic>>()
          .map(HourlyOccupancyItem.fromJson)
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'venueName': venueName,
      'todayRevenue': todayRevenue,
      'revenueGrowthLabel': revenueGrowthLabel,
      'collectedDeposit': collectedDeposit,
      'totalBookings': totalBookings,
      'courtCapacityLabel': courtCapacityLabel,
      'cancelledOrNoShow': cancelledOrNoShow,
      'cancelRateLabel': cancelRateLabel,
      'hourlyOccupancy':
          hourlyOccupancy.map((HourlyOccupancyItem item) => item.toJson()).toList(),
    };
  }
}
