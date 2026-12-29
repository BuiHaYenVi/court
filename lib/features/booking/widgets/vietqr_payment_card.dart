import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/booking_payment_model.dart';

class VietQrPaymentCard extends StatelessWidget {
  const VietQrPaymentCard({
    super.key,
    required this.payment,
    required this.paymentStatus,
    required this.isCheckingPayment,
    required this.onCopyAccountNumber,
    required this.onCopyTransferContent,
    required this.onCheckPaymentTap,
  });

  final BookingPaymentModel payment;
  final PaymentStatus paymentStatus;
  final bool isCheckingPayment;
  final VoidCallback onCopyAccountNumber;
  final VoidCallback onCopyTransferContent;
  final VoidCallback onCheckPaymentTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const Expanded(
                child: Text(
                  'Chuyển khoản nhanh VietQR',
                  style: AppTextStyles.cardTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: AppRadius.badgeBorder,
                ),
                child: const Text(
                  'Napas 24/7',
                  style: AppTextStyles.paymentBadge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: Container(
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
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(
                    width: 164,
                    height: 164,
                    child: CustomPaint(
                      painter: _VietQrPainter(),
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Quét mã bằng ứng dụng ngân hàng bất kỳ',
                    style: AppTextStyles.priceCaption,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _TransferInfoTile(
            label: 'Ngân hàng',
            value: payment.bankName,
            trailing: Text(
              payment.accountHolder,
              style: AppTextStyles.sectionCount,
            ),
          ),
          const SizedBox(height: 10),
          _TransferInfoTile(
            label: 'Số tài khoản',
            value: payment.accountNumber,
            trailing: _CopyActionButton(onTap: onCopyAccountNumber),
          ),
          const SizedBox(height: 10),
          _TransferInfoTile(
            label: 'Nội dung chuyển khoản',
            value: payment.transferContent,
            valueColor: AppColors.primaryDark,
            trailing: _CopyActionButton(onTap: onCopyTransferContent),
          ),
          const SizedBox(height: 14),
          _PaymentWebhookBanner(
            paymentStatus: paymentStatus,
            isCheckingPayment: isCheckingPayment,
            onTap: paymentStatus == PaymentStatus.pending
                ? onCheckPaymentTap
                : null,
          ),
        ],
      ),
    );
  }
}

class _TransferInfoTile extends StatelessWidget {
  const _TransferInfoTile({
    required this.label,
    required this.value,
    required this.trailing,
    this.valueColor,
  });

  final String label;
  final String value;
  final Widget trailing;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: AppRadius.inputBorder,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: AppTextStyles.priceCaption,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppTextStyles.summaryFieldValue.copyWith(
                    color: valueColor ?? AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          trailing,
        ],
      ),
    );
  }
}

class _CopyActionButton extends StatelessWidget {
  const _CopyActionButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.badgeBorder,
        side: BorderSide(color: AppColors.border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.copy_rounded,
                size: 14,
                color: AppColors.primaryDark,
              ),
              SizedBox(width: 5),
              Text(
                'Sao chép',
                style: AppTextStyles.copyButtonLabel,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentWebhookBanner extends StatelessWidget {
  const _PaymentWebhookBanner({
    required this.paymentStatus,
    required this.isCheckingPayment,
    required this.onTap,
  });

  final PaymentStatus paymentStatus;
  final bool isCheckingPayment;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = switch (paymentStatus) {
      PaymentStatus.pending => AppColors.primarySoft,
      PaymentStatus.confirmed => AppColors.primarySoft,
      PaymentStatus.expired => AppColors.slotBookedBackground,
    };

    final Color contentColor = switch (paymentStatus) {
      PaymentStatus.pending => AppColors.primaryDark,
      PaymentStatus.confirmed => AppColors.primaryDark,
      PaymentStatus.expired => AppColors.slotBookedText,
    };

    final String message = switch (paymentStatus) {
      PaymentStatus.pending =>
        'Đang chờ hệ thống tự động xác nhận chuyển khoản (10–30 giây)',
      PaymentStatus.confirmed =>
        'Hệ thống đã tự động xác nhận thanh toán thành công!',
      PaymentStatus.expired =>
        'Đã hết thời gian giữ chỗ. Vui lòng chọn lại khung giờ mới.',
    };

    final Widget leadingIcon = switch (paymentStatus) {
      PaymentStatus.pending => isCheckingPayment
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primaryDark,
              ),
            )
          : const Icon(
              Icons.sync_rounded,
              size: 18,
              color: AppColors.primaryDark,
            ),
      PaymentStatus.confirmed => const Icon(
          Icons.check_circle_rounded,
          size: 18,
          color: AppColors.primaryDark,
        ),
      PaymentStatus.expired => const Icon(
          Icons.error_outline_rounded,
          size: 18,
          color: AppColors.slotBookedText,
        ),
    };

    return Material(
      color: backgroundColor,
      borderRadius: AppRadius.inputBorder,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: <Widget>[
              leadingIcon,
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: AppTextStyles.paymentSyncText.copyWith(
                    color: contentColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VietQrPainter extends CustomPainter {
  const _VietQrPainter();

  static const int _gridSize = 15;

  static const List<List<int>> _dataModules = <List<int>>[
    <int>[6, 1],
    <int>[8, 1],
    <int>[7, 2],
    <int>[6, 3],
    <int>[8, 4],
    <int>[1, 6],
    <int>[3, 6],
    <int>[4, 6],
    <int>[10, 6],
    <int>[12, 6],
    <int>[13, 6],
    <int>[2, 7],
    <int>[4, 7],
    <int>[11, 7],
    <int>[13, 7],
    <int>[1, 8],
    <int>[3, 8],
    <int>[10, 8],
    <int>[12, 8],
    <int>[14, 8],
    <int>[6, 10],
    <int>[8, 10],
    <int>[10, 10],
    <int>[12, 10],
    <int>[13, 10],
    <int>[7, 11],
    <int>[9, 11],
    <int>[11, 11],
    <int>[14, 11],
    <int>[6, 12],
    <int>[8, 12],
    <int>[10, 12],
    <int>[12, 12],
    <int>[13, 12],
    <int>[7, 13],
    <int>[11, 13],
    <int>[14, 13],
    <int>[6, 14],
    <int>[9, 14],
    <int>[10, 14],
    <int>[13, 14],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final double cell = size.width / _gridSize;
    final Paint darkPaint = Paint()..color = AppColors.textPrimary;
    final Paint surfacePaint = Paint()..color = AppColors.surface;
    final Paint accentPaint = Paint()..color = AppColors.primaryDark;

    _drawFinder(canvas, 0, 0, cell, darkPaint, surfacePaint);
    _drawFinder(canvas, 10, 0, cell, darkPaint, surfacePaint);
    _drawFinder(canvas, 0, 10, cell, darkPaint, surfacePaint);

    for (final List<int> coords in _dataModules) {
      final Rect rect = Rect.fromLTWH(
        coords[0] * cell + 0.6,
        coords[1] * cell + 0.6,
        cell - 1.2,
        cell - 1.2,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2.5)),
        darkPaint,
      );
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
