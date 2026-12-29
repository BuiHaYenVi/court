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
    final bool hasQrUrl = payment.vietQrUrl.trim().isNotEmpty;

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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(
                    width: 220,
                    height: 220,
                    child: hasQrUrl
                        ? Image.network(
                            payment.vietQrUrl,
                            fit: BoxFit.contain,
                            loadingBuilder: (
                              BuildContext context,
                              Widget child,
                              ImageChunkEvent? loadingProgress,
                            ) {
                              if (loadingProgress == null) {
                                return child;
                              }
                              return const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: AppColors.primary,
                                ),
                              );
                            },
                            errorBuilder: (
                              BuildContext context,
                              Object error,
                              StackTrace? stackTrace,
                            ) {
                              return const _QrFallbackPlaceholder(
                                message:
                                    'Không tải được ảnh QR.\nBạn vẫn có thể chuyển khoản theo thông tin bên dưới.',
                              );
                            },
                          )
                        : const _QrFallbackPlaceholder(
                            message:
                                'Chưa có ảnh VietQR.\nVui lòng chuyển khoản theo thông tin bên dưới.',
                          ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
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
          if (paymentStatus == PaymentStatus.confirmed &&
              payment.qrToken != null &&
              payment.qrToken!.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            _TransferInfoTile(
              label: 'Mã vé QR Check-in',
              value: payment.qrToken!,
              valueColor: AppColors.primaryDark,
              trailing: const Icon(
                Icons.verified_rounded,
                size: 20,
                color: AppColors.primary,
              ),
            ),
          ],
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

class _QrFallbackPlaceholder extends StatelessWidget {
  const _QrFallbackPlaceholder({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: AppRadius.inputBorder,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Icon(
            Icons.qr_code_2_rounded,
            size: 56,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: AppTextStyles.priceCaption,
            textAlign: TextAlign.center,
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
        'Đang tự động kiểm tra chuyển khoản (chạm để kiểm tra ngay)',
      PaymentStatus.confirmed =>
        'Thanh toán thành công! Sân của bạn đã được xác nhận.',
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
