class PayoutBreakdown {
  const PayoutBreakdown({
    required this.commissionAmount,
    required this.netPayout,
  });

  final int commissionAmount;
  final int netPayout;
}

const double defaultCommissionRate = 0.10;

int resolveSlotPrice({
  required int basePrice,
  required int startHour,
  int? peakStartHour,
  int? peakPricePerHour,
}) {
  if (peakStartHour != null &&
      peakPricePerHour != null &&
      peakPricePerHour > 0 &&
      startHour >= peakStartHour) {
    return peakPricePerHour;
  }
  return basePrice;
}

PayoutBreakdown calculateBookingPayout({
  required int totalAmount,
  required int depositAmount,
  required int refundAmount,
  required String status,
  double commissionRate = defaultCommissionRate,
}) {
  final bool isEligible = status == 'checked_in' || status == 'completed';
  if (!isEligible || totalAmount <= 0) {
    return const PayoutBreakdown(commissionAmount: 0, netPayout: 0);
  }

  final int commission = (totalAmount * commissionRate).round();
  final int net = (depositAmount - refundAmount) - commission;

  return PayoutBreakdown(
    commissionAmount: commission,
    netPayout: net,
  );
}
