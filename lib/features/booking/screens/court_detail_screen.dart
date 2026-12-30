import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_view.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/screens/login_screen.dart';
import '../models/booking_payment_model.dart';
import '../models/court_detail_model.dart';
import '../providers/booking_provider.dart';
import '../widgets/booking_bottom_bar.dart';
import '../widgets/cancellation_policy_card.dart';
import '../widgets/court_detail_header.dart';
import '../widgets/court_info_card.dart';
import '../widgets/date_picker_strip.dart';
import '../widgets/time_slot_matrix.dart';
import 'booking_payment_screen.dart';

class CourtDetailScreen extends StatefulWidget {
  const CourtDetailScreen({
    super.key,
    required this.courtId,
  });

  final String courtId;

  @override
  State<CourtDetailScreen> createState() => _CourtDetailScreenState();
}

class _CourtDetailScreenState extends State<CourtDetailScreen> {
  static const double _headerHeight = 236;
  static const double _cardOverlap = 30;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<BookingProvider>().loadCourtDetail(widget.courtId);
    });
  }

  void _handleShareTap(CourtDetailModel courtDetail) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Đã sao chép liên kết chia sẻ ${courtDetail.name}.'),
        ),
      );
  }

  Future<void> _handleFavoriteTap(BookingProvider provider) async {
    final AuthProvider authProvider = context.read<AuthProvider>();
    if (authProvider.isGuest) {
      final bool loggedIn = await LoginScreen.show(context);
      if (!mounted || !loggedIn) {
        return;
      }
      if (context.read<AuthProvider>().isOwner) {
        return;
      }
    }
    await provider.toggleFavorite();
  }

  Future<void> _handleContinueBooking(BookingProvider provider) async {
    final CourtDetailModel? courtDetail = provider.courtDetail;
    final BookingDateOption? selectedDate = provider.selectedDate;
    if (courtDetail == null ||
        selectedDate == null ||
        provider.selectedSlots.isEmpty) {
      return;
    }

    final AuthProvider authProvider = context.read<AuthProvider>();
    if (authProvider.isGuest) {
      final bool loggedIn = await LoginScreen.show(context);
      if (!mounted || !loggedIn) {
        return;
      }
      if (context.read<AuthProvider>().isOwner) {
        return;
      }
    }

    final bool accepted = await CancellationPolicyCard.showPolicySheet(
      context,
      requireConfirmation: true,
    );
    if (!mounted || !accepted) {
      return;
    }

    final BookingHoldRequest holdRequest = BookingHoldRequest(
      courtDetail: courtDetail,
      selectedDate: selectedDate,
      selectedSlots: provider.selectedSlots,
    );

    final String? result = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => BookingPaymentScreen(holdRequest: holdRequest),
      ),
    );
    if (!mounted) {
      return;
    }
    if (result == BookingPaymentScreen.conflictResult) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Khung giờ này vừa có người khác giữ hoặc đặt.'),
          ),
        );
      await provider.retrySlots();
    }
  }

  @override
  Widget build(BuildContext context) {
    final BookingProvider provider = context.watch<BookingProvider>();
    final CourtDetailModel? courtDetail = provider.courtDetail;
    final bool showBottomBar =
        courtDetail != null && !provider.isLoading && !provider.hasError;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: _buildBody(provider, courtDetail),
      bottomNavigationBar: showBottomBar
          ? BookingBottomBar(
              selectedCount: provider.selectedCount,
              totalPrice: provider.totalPrice,
              isEnabled: provider.canContinue,
              onContinueTap: () => _handleContinueBooking(provider),
            )
          : null,
    );
  }

  Widget _buildBody(BookingProvider provider, CourtDetailModel? courtDetail) {
    if (provider.isLoading) {
      return SafeArea(
        child: Column(
          children: <Widget>[
            _StateTopBar(onBackTap: () => Navigator.of(context).pop()),
            const Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: AppLoadingView(itemCount: 2),
              ),
            ),
          ],
        ),
      );
    }

    if (provider.hasError) {
      return SafeArea(
        child: Column(
          children: <Widget>[
            _StateTopBar(onBackTap: () => Navigator.of(context).pop()),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: AppErrorView(
                    message: provider.errorMessage!,
                    onRetry: provider.retry,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (courtDetail == null) {
      return SafeArea(
        child: Column(
          children: <Widget>[
            _StateTopBar(onBackTap: () => Navigator.of(context).pop()),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: AppEmptyView(
                    title: 'Không tìm thấy thông tin sân',
                    message: 'Cụm sân này hiện không khả dụng.',
                    actionLabel: 'Quay lại',
                    onAction: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return SafeArea(
      top: false,
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Stack(
              children: <Widget>[
                CourtDetailHeader(
                  height: _headerHeight,
                  imageUrl: courtDetail.imageUrl,
                  isFavorite: courtDetail.isFavorite,
                  onBackTap: () => Navigator.of(context).pop(),
                  onShareTap: () => _handleShareTap(courtDetail),
                  onFavoriteTap: () => _handleFavoriteTap(provider),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    _headerHeight - _cardOverlap,
                    16,
                    0,
                  ),
                  child: CourtInfoCard(courtDetail: courtDetail),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: DatePickerStrip(
                dates: provider.dates,
                selectedDate: provider.selectedDate,
                onDateSelected: provider.selectDate,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TimeSlotMatrix(
                pricePerHour: courtDetail.pricePerHour,
                courtNames: provider.courtNames,
                timeLabels: provider.timeLabels,
                timeSlots: provider.timeSlots,
                isLoading: provider.isLoadingSlots,
                errorMessage: provider.slotsErrorMessage,
                onRetry: provider.retrySlots,
                onSlotTap: provider.toggleSlotSelection,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StateTopBar extends StatelessWidget {
  const _StateTopBar({required this.onBackTap});

  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
      child: Row(
        children: <Widget>[
          IconButton(
            onPressed: onBackTap,
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.textPrimary,
            ),
          ),
          const Text(
            'Chi tiết sân',
            style: AppTextStyles.sectionTitle,
          ),
        ],
      ),
    );
  }
}
