import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../models/qr_checkin_result_model.dart';
import '../providers/owner_bookings_provider.dart';
import '../providers/owner_qr_provider.dart';

class OwnerQrScannerScreen extends StatefulWidget {
  const OwnerQrScannerScreen({super.key});

  @override
  State<OwnerQrScannerScreen> createState() => _OwnerQrScannerScreenState();
}

class _OwnerQrScannerScreenState extends State<OwnerQrScannerScreen> {
  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submitCheckIn() async {
    final OwnerQrProvider qrProvider = context.read<OwnerQrProvider>();
    final bool ok = await qrProvider.submitCheckIn(_codeController.text);
    if (!mounted) {
      return;
    }
    if (ok) {
      context.read<OwnerBookingsProvider>().loadBookings();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Check-in thành công!')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final OwnerQrProvider provider = context.watch<OwnerQrProvider>();
    final QrCheckinResultModel? result = provider.lastResult;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                'Check-in QR / Mã đơn',
                style: AppTextStyles.screenHeaderTitle,
              ),
              const SizedBox(height: 6),
              const Text(
                'Nhập mã QR trên vé khách (SBCHECKIN-...) hoặc mã đơn (#SB...) để xác nhận nhận sân.',
                style: AppTextStyles.cardSubtitle,
              ),
              const SizedBox(height: 16),
              Container(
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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    TextField(
                      controller: _codeController,
                      enabled: !provider.isSubmitting,
                      textCapitalization: TextCapitalization.characters,
                      onSubmitted: (_) =>
                          provider.isSubmitting ? null : _submitCheckIn(),
                      decoration: InputDecoration(
                        hintText: 'VD: SBCHECKIN-SB6S7RYG-... hoặc SB6S7RYG',
                        hintStyle: AppTextStyles.searchHint,
                        filled: true,
                        fillColor: AppColors.inputFill,
                        prefixIcon: const Icon(
                          Icons.qr_code_2_rounded,
                          color: AppColors.primaryDark,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: AppRadius.inputBorder,
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: provider.isSubmitting ? null : _submitCheckIn,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryDark,
                        foregroundColor: AppColors.textOnPrimary,
                        disabledBackgroundColor:
                            AppColors.buttonDisabledBackground,
                        minimumSize: const Size(double.infinity, 48),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.buttonBorder,
                        ),
                      ),
                      icon: provider.isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.textOnPrimary,
                              ),
                            )
                          : const Icon(Icons.verified_rounded, size: 18),
                      label: const Text('Xác nhận Check-in'),
                    ),
                  ],
                ),
              ),
              if (provider.hasError) ...<Widget>[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    color: AppColors.errorSoft,
                    borderRadius: AppRadius.cardBorder,
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.error,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          provider.errorMessage!,
                          style: AppTextStyles.bookingStatusCancelled,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (result != null) ...<Widget>[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: AppRadius.cardBorder,
                    border: Border.all(color: AppColors.primary, width: 1.2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primaryDark,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Check-in thành công • ${result.bookingCode}',
                              style: AppTextStyles.cardTitle,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Cụm sân: ${result.venueName}',
                        style: AppTextStyles.bookingTimeText,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Khách hàng: ${result.customerName}',
                        style: AppTextStyles.bookingAddressText,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          const Text(
                            'Cần thu thêm tại sân',
                            style: AppTextStyles.remainingCollectLabel,
                          ),
                          Text(
                            CurrencyFormatter.formatVnd(result.remainingAmount),
                            style: AppTextStyles.remainingCollectValue,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
