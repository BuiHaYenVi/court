import 'package:sportbooking_api/utils/refund_policy_calculator.dart';
import 'package:test/test.dart';

void main() {
  group('calculateRefundTier (5 tiers)', () {
    const int deposit = 100000;

    test('>= 48h refunds 100% and allows reschedule', () {
      final RefundCalculation r1 = calculateRefundTier(
        hoursBefore: 48.0,
        depositAmount: deposit,
        isConfirmed: true,
      );
      expect(r1.policyCode, 'REFUND_48H_PLUS');
      expect(r1.refundPercent, 100);
      expect(r1.refundAmount, 100000);
      expect(r1.allowReschedule, isTrue);

      final RefundCalculation r2 = calculateRefundTier(
        hoursBefore: 72.5,
        depositAmount: deposit,
        isConfirmed: true,
      );
      expect(r2.refundPercent, 100);
    });

    test('24h to <48h refunds 70% and allows reschedule', () {
      final RefundCalculation r1 = calculateRefundTier(
        hoursBefore: 47.9,
        depositAmount: deposit,
        isConfirmed: true,
      );
      expect(r1.policyCode, 'REFUND_24_48H');
      expect(r1.refundPercent, 70);
      expect(r1.refundAmount, 70000);
      expect(r1.allowReschedule, isTrue);

      final RefundCalculation r2 = calculateRefundTier(
        hoursBefore: 24.0,
        depositAmount: deposit,
        isConfirmed: true,
      );
      expect(r2.refundPercent, 70);
      expect(r2.allowReschedule, isTrue);
    });

    test('12h to <24h refunds 50% and allows reschedule', () {
      final RefundCalculation r1 = calculateRefundTier(
        hoursBefore: 23.9,
        depositAmount: deposit,
        isConfirmed: true,
      );
      expect(r1.policyCode, 'REFUND_12_24H');
      expect(r1.refundPercent, 50);
      expect(r1.refundAmount, 50000);
      expect(r1.allowReschedule, isTrue);

      final RefundCalculation r2 = calculateRefundTier(
        hoursBefore: 12.0,
        depositAmount: deposit,
        isConfirmed: true,
      );
      expect(r2.refundPercent, 50);
      expect(r2.allowReschedule, isTrue);
    });

    test('6h to <12h refunds 30% and disallows reschedule', () {
      final RefundCalculation r1 = calculateRefundTier(
        hoursBefore: 11.9,
        depositAmount: deposit,
        isConfirmed: true,
      );
      expect(r1.policyCode, 'REFUND_6_12H');
      expect(r1.refundPercent, 30);
      expect(r1.refundAmount, 30000);
      expect(r1.allowReschedule, isFalse);

      final RefundCalculation r2 = calculateRefundTier(
        hoursBefore: 6.0,
        depositAmount: deposit,
        isConfirmed: true,
      );
      expect(r2.refundPercent, 30);
      expect(r2.allowReschedule, isFalse);
    });

    test('<6h or past refunds 0% and disallows reschedule', () {
      final RefundCalculation r1 = calculateRefundTier(
        hoursBefore: 5.9,
        depositAmount: deposit,
        isConfirmed: true,
      );
      expect(r1.policyCode, 'REFUND_UNDER_6H');
      expect(r1.refundPercent, 0);
      expect(r1.refundAmount, 0);
      expect(r1.allowReschedule, isFalse);

      final RefundCalculation r2 = calculateRefundTier(
        hoursBefore: -1.0,
        depositAmount: deposit,
        isConfirmed: true,
      );
      expect(r2.refundPercent, 0);
      expect(r2.refundAmount, 0);
      expect(r2.allowReschedule, isFalse);
    });

    test('held (unpaid) booking always refunds 0', () {
      final RefundCalculation r = calculateRefundTier(
        hoursBefore: 72.0,
        depositAmount: deposit,
        isConfirmed: false,
      );
      expect(r.refundPercent, 0);
      expect(r.refundAmount, 0);
    });
  });
}
