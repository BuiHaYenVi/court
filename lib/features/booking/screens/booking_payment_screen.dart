import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_view.dart';
import '../models/booking_payment_model.dart';
import '../providers/booking_payment_provider.dart';
import '../widgets/booking_summary_card.dart';
import '../widgets/cancellation_policy_card.dart';
import '../widgets/hold_countdown_banner.dart';
import '../widgets/vietqr_payment_card.dart';

class BookingPaymentScreen extends StatefulWidget {
  const BookingPaymentScreen({
    super.key,
    this.holdRequest,
  });

  final BookingHoldRequest? holdRequest;

  static const String conflictResult = 'conflict';

  @override
  State<BookingPaymentScreen> createState() => _BookingPaymentScreenState();
}

class _BookingPaymentScreenState extends State<BookingPaymentScreen> {
  late final BookingPaymentProvider _paymentProvider;
  bool _hasHandledConflict = false;

  @override
  void initState() {
    super.initState();
    _paymentProvider = context.read<BookingPaymentProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        return;
      }
      await _paymentProvider.initializePayment(widget.holdRequest);
      if (!mounted || _hasHandledConflict) {
        return;
      }
      if (_paymentProvider.isConflictError) {
        _hasHandledConflict = true;
        Navigator.of(context).pop(BookingPaymentScreen.conflictResult);
      }
    });
  }

  @override
  void dispose() {
    _paymentProvider.resetState(notify: false);
    super.dispose();
  }

  Future<void> _handleCopy(String value, String label) async {
    await _paymentProvider.copyToClipboard(value);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Đã sao chép $label'),
        ),
      );
  }

  Future<void> _handleCheckWebhook() async {
    final bool confirmed = await _paymentProvider.confirmPaymentWebhook();
    if (!mounted) {
      return;
    }
    if (confirmed) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Đã xác nhận thanh toán cọc thành công!'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final BookingPaymentProvider provider =
        context.watch<BookingPaymentProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: Material(
              color: AppColors.surface,
              shape: const CircleBorder(
                side: BorderSide(color: AppColors.border, width: 1),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                child: const SizedBox(
                  width: 38,
                  height: 38,
                  child: Icon(
                    Icons.arrow_back_rounded,
                    size: 20,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
        title: const Text(
          'Thanh toán giữ sân',
          style: AppTextStyles.sectionTitle,
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.divider),
        ),
      ),
      body: SafeArea(
        top: false,
        child: _buildBody(provider),
      ),
    );
  }

  Widget _buildBody(BookingPaymentProvider provider) {
    if (provider.isLoading) {
      return const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: AppLoadingView(itemCount: 2),
      );
    }

    if (provider.hasError) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: AppErrorView(
            message: provider.errorMessage!,
            onRetry: provider.retry,
          ),
        ),
      );
    }

    final BookingPaymentModel? payment = provider.payment;
    if (payment == null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: AppEmptyView(
            title: 'Chưa có thông tin thanh toán',
            message: 'Vui lòng chọn khung giờ chơi để tạo mã thanh toán VietQR.',
            actionLabel: 'Quay lại',
            onAction: () => Navigator.of(context).pop(),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          HoldCountdownBanner(
            formattedCountdown: provider.formattedCountdown,
            paymentStatus: provider.paymentStatus,
          ),
          const SizedBox(height: 16),
          BookingSummaryCard(payment: payment),
          const SizedBox(height: 16),
          VietQrPaymentCard(
            payment: payment,
            paymentStatus: provider.paymentStatus,
            isCheckingPayment: provider.isCheckingPayment,
            onCopyAccountNumber: () => _handleCopy(
              payment.accountNumber,
              'số tài khoản',
            ),
            onCopyTransferContent: () => _handleCopy(
              payment.transferContent,
              'nội dung chuyển khoản',
            ),
            onCheckPaymentTap: _handleCheckWebhook,
          ),
          const SizedBox(height: 16),
          CancellationPolicyCard(
            isExpanded: provider.isPolicyExpanded,
            onToggle: provider.togglePolicyExpanded,
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: () => CancellationPolicyCard.showPolicySheet(context),
              icon: const Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: AppColors.primaryDark,
              ),
              label: const Text(
                'Xem lại chính sách hủy hoàn tiền',
                style: AppTextStyles.policyRefundFull,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
