import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/my_booking_model.dart';

class QrCheckinModal extends StatelessWidget {
  const QrCheckinModal({
    super.key,
    required this.booking,
  });

  final MyBookingItem booking;

  static Future<void> show(
    BuildContext context, {
    required MyBookingItem booking,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.sheetTopBorder,
      ),
      builder: (_) => QrCheckinModal(booking: booking),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 40,
              height: 4,
              decoration: const BoxDecoration(
                color: AppColors.border,
                borderRadius: AppRadius.pillBorder,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                const Text(
                  'Vé QR Check-in',
                  style: AppTextStyles.sectionTitle,
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: AppRadius.pillBorder,
                  ),
                  child: Text(
                    booking.bookingCode,
                    style: AppTextStyles.paymentBadge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: AppRadius.inputBorder,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    booking.courtName,
                    style: AppTextStyles.cardTitle,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.access_time_rounded,
                        size: 15,
                        color: AppColors.primaryDark,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          booking.timeLabel,
                          style: AppTextStyles.bookingTimeText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          booking.address,
                          style: AppTextStyles.bookingAddressText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.containerBorder,
                border: Border.all(
                  color: AppColors.primary,
                  width: 1.4,
                ),
              ),
              child: Column(
                children: <Widget>[
                  SizedBox(
                    width: 184,
                    height: 184,
                    child: CustomPaint(
                      painter: _CheckinQrPainter(seed: booking.qrPayload),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    booking.qrPayload,
                    style: AppTextStyles.locationTitle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Đưa mã QR này cho nhân viên lễ tân khi đến nhận sân',
                    style: AppTextStyles.priceCaption,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: AppColors.textOnPrimary,
                  minimumSize: const Size(double.infinity, 46),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.buttonBorder,
                  ),
                ),
                child: const Text('Đóng'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckinQrPainter extends CustomPainter {
  const _CheckinQrPainter({required this.seed});

  final String seed;

  static const int _gridSize = 15;

  @override
  void paint(Canvas canvas, Size size) {
    final double cell = size.width / _gridSize;
    final Paint darkPaint = Paint()..color = AppColors.textPrimary;
    final Paint surfacePaint = Paint()..color = AppColors.surface;
    final Paint accentPaint = Paint()..color = AppColors.primaryDark;

    _drawFinder(canvas, 0, 0, cell, darkPaint, surfacePaint);
    _drawFinder(canvas, 10, 0, cell, darkPaint, surfacePaint);
    _drawFinder(canvas, 0, 10, cell, darkPaint, surfacePaint);

    final int hash = seed.codeUnits.fold<int>(
      17,
      (int acc, int unit) => (acc * 31 + unit) & 0x7FFFFFFF,
    );

    for (int row = 0; row < _gridSize; row++) {
      for (int col = 0; col < _gridSize; col++) {
        if (_isReservedCell(row, col)) {
          continue;
        }
        final int bit = (hash + row * 19 + col * 13 + row * col * 7) % 3;
        if (bit == 0) {
          final Rect rect = Rect.fromLTWH(
            col * cell + 0.6,
            row * cell + 0.6,
            cell - 1.2,
            cell - 1.2,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(2.2)),
            darkPaint,
          );
        }
      }
    }

    final Rect centerOuter = Rect.fromLTWH(
      6 * cell,
      6 * cell,
      3 * cell,
      3 * cell,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(centerOuter, const Radius.circular(6)),
      accentPaint,
    );

    final Rect centerInner = Rect.fromLTWH(
      6.85 * cell,
      6.85 * cell,
      1.3 * cell,
      1.3 * cell,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(centerInner, const Radius.circular(2.5)),
      surfacePaint,
    );
  }

  bool _isReservedCell(int row, int col) {
    final bool topLeft = row < 6 && col < 6;
    final bool topRight = row < 6 && col >= 9;
    final bool bottomLeft = row >= 9 && col < 6;
    final bool center = row >= 6 && row <= 8 && col >= 6 && col <= 8;
    return topLeft || topRight || bottomLeft || center;
  }

  void _drawFinder(
    Canvas canvas,
    int startCol,
    int startRow,
    double cell,
    Paint darkPaint,
    Paint surfacePaint,
  ) {
    final Rect outer = Rect.fromLTWH(
      startCol * cell,
      startRow * cell,
      5 * cell,
      5 * cell,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(outer, const Radius.circular(6)),
      darkPaint,
    );

    final Rect middle = Rect.fromLTWH(
      (startCol + 0.85) * cell,
      (startRow + 0.85) * cell,
      3.3 * cell,
      3.3 * cell,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(middle, const Radius.circular(3.5)),
      surfacePaint,
    );

    final Rect inner = Rect.fromLTWH(
      (startCol + 1.65) * cell,
      (startRow + 1.65) * cell,
      1.7 * cell,
      1.7 * cell,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(inner, const Radius.circular(2)),
      darkPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CheckinQrPainter oldDelegate) =>
      oldDelegate.seed != seed;
}
