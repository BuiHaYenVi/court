import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_view.dart';
import '../models/owner_schedule_model.dart';
import '../providers/owner_schedule_provider.dart';
import '../widgets/lock_slot_bottom_sheet.dart';
import '../widgets/owner_schedule_header.dart';
import '../widgets/owner_time_grid.dart';
import '../widgets/schedule_legend_card.dart';

class OwnerScheduleScreen extends StatefulWidget {
  const OwnerScheduleScreen({super.key});

  @override
  State<OwnerScheduleScreen> createState() => _OwnerScheduleScreenState();
}

class _OwnerScheduleScreenState extends State<OwnerScheduleScreen> {
  late final OwnerScheduleProvider _scheduleProvider;

  @override
  void initState() {
    super.initState();
    _scheduleProvider = context.read<OwnerScheduleProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _scheduleProvider.initialize();
    });
  }

  @override
  void dispose() {
    _scheduleProvider.stopCountdown();
    super.dispose();
  }

  Future<void> _openLockSlotSheet({
    String? initialCourtName,
    String? initialTimeLabel,
  }) async {
    final List<String> courtNames = _scheduleProvider.courtNames.isNotEmpty
        ? _scheduleProvider.courtNames
        : const <String>['Sân 1', 'Sân 2', 'Sân 3'];
    final List<String> timeLabels = _scheduleProvider.timeLabels.isNotEmpty
        ? _scheduleProvider.timeLabels
        : const <String>['17:00', '18:00', '19:00', '20:00'];

    final LockSlotFormResult? result = await LockSlotBottomSheet.show(
      context,
      courtNames: courtNames,
      timeLabels: timeLabels,
      initialCourtName: initialCourtName,
      initialTimeLabel: initialTimeLabel,
    );

    if (!mounted || result == null) {
      return;
    }

    final bool success = await _scheduleProvider.lockSlot(
      courtName: result.courtName,
      timeLabel: result.timeLabel,
      mode: result.mode,
      customerNote: result.customerNote,
    );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Đã khóa ${result.courtName} lúc ${result.timeLabel} (${result.mode.label}).'
                : 'Không thể khóa giờ lúc này. Vui lòng thử lại.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final OwnerScheduleProvider provider =
        context.watch<OwnerScheduleProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: provider.isSubmitting ? null : () => _openLockSlotSheet(),
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.textOnPrimary,
        elevation: 3,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.pillBorder,
        ),
        icon: const Icon(Icons.add_rounded, size: 20),
        label: const Text(
          'Khóa giờ / Tạo lịch cố định',
          style: AppTextStyles.primaryButton,
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            OwnerScheduleHeader(
              venueName: provider.venueName,
              totalSessionsToday: provider.totalSessionsToday,
              availableCount: provider.availableCount,
              formattedDate: provider.formattedSelectedDate,
              onPreviousDate: provider.goToPreviousDay,
              onNextDate: provider.goToNextDay,
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: provider.loadSchedule,
                child: _buildBody(provider),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(OwnerScheduleProvider provider) {
    if (provider.isLoading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: const <Widget>[
          AppLoadingView(itemCount: 2),
        ],
      );
    }

    if (provider.hasError) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 32, 16, 96),
        children: <Widget>[
          AppErrorView(
            message: provider.errorMessage!,
            onRetry: provider.retry,
          ),
        ],
      );
    }

    if (provider.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 32, 16, 96),
        children: const <Widget>[
          AppEmptyView(
            title: 'Chưa có lịch sân trong ngày',
            message: 'Hãy chọn ngày khác hoặc tạo khung giờ mới cho cụm sân.',
            icon: Icons.calendar_today_rounded,
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: <Widget>[
        const ScheduleLegendCard(),
        const SizedBox(height: 16),
        OwnerTimeGrid(
          timeRangeLabel: provider.timeRangeLabel,
          courtNames: provider.courtNames,
          timeLabels: provider.timeLabels,
          slots: provider.slots,
          onAvailableSlotTap: (OwnerScheduleSlot slot) {
            _openLockSlotSheet(
              initialCourtName: slot.courtName,
              initialTimeLabel: slot.timeLabel,
            );
          },
        ),
      ],
    );
  }
}
