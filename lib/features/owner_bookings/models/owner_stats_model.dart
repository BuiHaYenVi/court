class OwnerDashboardStats {
  const OwnerDashboardStats({
    required this.venueId,
    required this.venueName,
    required this.range,
    required this.startDate,
    required this.endDate,
    required this.totalBookings,
    required this.confirmedCount,
    required this.checkedInCount,
    required this.cancelledCount,
    required this.grossDeposit,
    required this.refundedAmount,
    required this.netRevenue,
    required this.occupiedSlots,
    required this.totalCapacitySlots,
    required this.occupancyRate,
  });

  final String venueId;
  final String venueName;
  final String range;
  final String startDate;
  final String endDate;
  final int totalBookings;
  final int confirmedCount;
  final int checkedInCount;
  final int cancelledCount;
  final int grossDeposit;
  final int refundedAmount;
  final int netRevenue;
  final int occupiedSlots;
  final int totalCapacitySlots;
  final double occupancyRate;

  factory OwnerDashboardStats.fromJson(Map<String, dynamic> json) {
    return OwnerDashboardStats(
      venueId: json['venueId'] as String? ?? '',
      venueName: json['venueName'] as String? ?? '',
      range: json['range'] as String? ?? 'week',
      startDate: json['startDate'] as String? ?? '',
      endDate: json['endDate'] as String? ?? '',
      totalBookings: (json['totalBookings'] as num?)?.toInt() ?? 0,
      confirmedCount: (json['confirmedCount'] as num?)?.toInt() ?? 0,
      checkedInCount: (json['checkedInCount'] as num?)?.toInt() ?? 0,
      cancelledCount: (json['cancelledCount'] as num?)?.toInt() ?? 0,
      grossDeposit: (json['grossDeposit'] as num?)?.toInt() ?? 0,
      refundedAmount: (json['refundedAmount'] as num?)?.toInt() ?? 0,
      netRevenue: (json['netRevenue'] as num?)?.toInt() ?? 0,
      occupiedSlots: (json['occupiedSlots'] as num?)?.toInt() ?? 0,
      totalCapacitySlots: (json['totalCapacitySlots'] as num?)?.toInt() ?? 0,
      occupancyRate: (json['occupancyRate'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
