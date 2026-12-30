import 'package:sportbooking_api/utils/time_validator.dart';
import 'package:test/test.dart';

void main() {
  group('VietnamTime (UTC+7)', () {
    final DateTime fixedUtc = DateTime.utc(2026, 12, 30, 8, 15);

    test('computes current Vietnam date and hour from UTC', () {
      final DateTime vn = VietnamTime.now(clockUtc: fixedUtc);
      expect(vn.year, 2026);
      expect(vn.month, 12);
      expect(vn.day, 30);
      expect(vn.hour, 15);
    });

    test('isPastDate checks strictly before Vietnam today', () {
      expect(VietnamTime.isPastDate('2026-12-29', clockUtc: fixedUtc), isTrue);
      expect(VietnamTime.isPastDate('2026-12-30', clockUtc: fixedUtc), isFalse);
      expect(VietnamTime.isPastDate('2026-12-31', clockUtc: fixedUtc), isFalse);
    });

    test('isPastSlot checks past dates and current/past hours today', () {
      expect(VietnamTime.isPastSlot('2026-12-29', 22, clockUtc: fixedUtc), isTrue);
      expect(VietnamTime.isPastSlot('2026-12-30', 14, clockUtc: fixedUtc), isTrue);
      expect(VietnamTime.isPastSlot('2026-12-30', 15, clockUtc: fixedUtc), isTrue);
      expect(VietnamTime.isPastSlot('2026-12-30', 16, clockUtc: fixedUtc), isFalse);
      expect(VietnamTime.isPastSlot('2026-12-31', 6, clockUtc: fixedUtc), isFalse);
    });
  });
}
