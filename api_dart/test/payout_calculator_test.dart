import 'package:sportbooking_api/utils/payout_calculator.dart';
import 'package:test/test.dart';

void main() {
  group('payout_calculator', () {
    test('calculates 10% commission on total_amount for checked_in booking', () {
      final PayoutBreakdown result = calculateBookingPayout(
        totalAmount: 110000,
        depositAmount: 55000,
        refundAmount: 0,
        status: 'checked_in',
      );
      expect(result.commissionAmount, 11000);
      expect(result.netPayout, 44000);
    });

    test('returns 0 commission and payout for cancelled booking', () {
      final PayoutBreakdown result = calculateBookingPayout(
        totalAmount: 110000,
        depositAmount: 55000,
        refundAmount: 55000,
        status: 'cancelled',
      );
      expect(result.commissionAmount, 0);
      expect(result.netPayout, 0);
    });

    test('resolves peak hour price correctly', () {
      expect(
        resolveSlotPrice(
          basePrice: 110000,
          startHour: 16,
          peakStartHour: 17,
          peakPricePerHour: 140000,
        ),
        110000,
      );
      expect(
        resolveSlotPrice(
          basePrice: 110000,
          startHour: 17,
          peakStartHour: 17,
          peakPricePerHour: 140000,
        ),
        140000,
      );
    });
  });
}
