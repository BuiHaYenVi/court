import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_error_view.dart';
import '../models/qr_checkin_result_model.dart';
import '../providers/owner_bookings_provider.dart';
import '../providers/owner_qr_provider.dart';
import '../widgets/qr_result_preview_card.dart';
import '../widgets/qr_scanner_header.dart';
import '../widgets/qr_scanner_viewfinder.dart';

class OwnerQrScannerScreen extends StatefulWidget {
  const OwnerQrScannerScreen({super.key});

  @override
  State<OwnerQrScannerScreen> createState() => _OwnerQrScannerScreenState();
}

class _OwnerQrScannerScreenState extends State<OwnerQrScannerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<OwnerQrProvider>().initialize();
    });
  }

  Future<void> _handleConfirmCheckIn(OwnerQrProvider qrProvider) async {
    final bool success = await qrProvider.confirmCheckIn();
    if (!mounted) {
      return;
    }
    if (success) {
      context.read<OwnerBookingsProvider>().loadBookings();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            duration: Duration(seconds: 2),
            content: Text('Check-in thành công'),
          ),
        );
    } else if (qrProvider.errorMessage != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(qrProvider.errorMessage!),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final OwnerQrProvider provider = context.watch<OwnerQrProvider>();

    return Scaffold(
      backgroundColor: AppColors.scannerBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            QrScannerHeader(
              isTorchOn: provider.isTorchOn,
              onToggleTorch: provider.toggleTorch,
            ),
            Expanded(
              child: QrScannerViewfinder(
                isScanning: provider.isScanning,
                isTorchOn: provider.isTorchOn,
                onSimulateScanTap: () => provider.onQrDetected(
                  OwnerQrProvider.demoQrPayload,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: _buildBottomPanel(provider),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomPanel(OwnerQrProvider provider) {
    if (provider.isLookingUp) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.cardBorder,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: AppColors.primary,
              ),
            ),
            SizedBox(width: 12),
            Text(
              'Đang kiểm tra thông tin mã QR...',
              style: AppTextStyles.locationTitle,
            ),
          ],
        ),
      );
    }

    if (provider.hasError && provider.scannedResult == null) {
      return AppErrorView(
        title: 'Không thể đọc mã QR',
        message: provider.errorMessage!,
        onRetry: provider.retryLastScan,
      );
    }

    final QrCheckinResultModel? result = provider.scannedResult;
    if (result != null) {
      return QrResultPreviewCard(
        result: result,
        isSubmitting: provider.isSubmitting,
        onConfirmCheckIn: () => _handleConfirmCheckIn(provider),
        onScanNext: provider.resetScanner,
      );
    }

    return SizedBox(
      width: double.infinity,
      child: Material(
        color: AppColors.scannerSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.buttonBorder,
          side: BorderSide(color: AppColors.scannerBorder, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => provider.onQrDetected(OwnerQrProvider.demoQrPayload),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  Icons.qr_code_scanner_rounded,
                  size: 18,
                  color: AppColors.scannerCaptionAccent,
                ),
                SizedBox(width: 8),
                Text(
                  'Giả lập quét mã QR (#8492)',
                  style: AppTextStyles.primaryButton,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
