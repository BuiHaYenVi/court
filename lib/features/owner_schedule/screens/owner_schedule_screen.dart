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

class OwnerScheduleScreen extends StatefulWidget {
  const OwnerScheduleScreen({super.key});

  @override
  State<OwnerScheduleScreen> createState() => _OwnerScheduleScreenState();
}

class _OwnerScheduleScreenState extends State<OwnerScheduleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<OwnerScheduleProvider>().initialize();
    });
  }

  String _formatDateLabel(DateTime date) {
    final String weekday = switch (date.weekday) {
      DateTime.monday => 'Thứ 2',
      DateTime.tuesday => 'Thứ 3',
      DateTime.wednesday => 'Thứ 4',
      DateTime.thursday => 'Thứ 5',
      DateTime.friday => 'Thứ 6',
      DateTime.saturday => 'Thứ 7',
      _ => 'Chủ nhật',
    };
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');
    return '$weekday, $day/$month/${date.year}';
  }

  bool _isPastSlot(DateTime selectedDate, int startHour) {
    final DateTime vnNow = DateTime.now().toUtc().add(const Duration(hours: 7));
    final DateTime targetDate = DateTime.utc(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );
    final DateTime todayVn = DateTime.utc(vnNow.year, vnNow.month, vnNow.day);
    if (targetDate.isBefore(todayVn)) {
      return true;
    }
    if (targetDate.isAfter(todayVn)) {
      return false;
    }
    return startHour <= vnNow.hour;
  }

  Future<void> _handleSlotTap(
    OwnerScheduleProvider provider,
    OwnerScheduleSlot slot,
  ) async {
    if (slot.status == OwnerSlotStatus.available) {
      if (_isPastSlot(provider.selectedDate, slot.startHour)) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Không thể khóa khung giờ đã qua.'),
            ),
          );
        return;
      }
      final String? reason = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.sheetTopBorder,
        ),
        builder: (_) => _BlockSlotSheet(slot: slot),
      );
      if (!mounted || reason == null) {
        return;
      }
      final bool ok = await provider.blockSlot(slot: slot, reason: reason);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? 'Đã khóa ${slot.courtName} • ${slot.timeLabel}.'
                  : (provider.actionErrorMessage ??
                      'Không thể khóa khung giờ.'),
            ),
          ),
        );
      return;
    }

    if (slot.status == OwnerSlotStatus.blocked && slot.blockId != null) {
      final bool? confirm = await showDialog<bool>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Text('Mở khóa khung giờ'),
            content: Text(
              'Bạn muốn mở khóa ${slot.courtName} • ${slot.timeLabel} (${slot.reason ?? "Walk-in"}) để khách online đặt lại?',
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Hủy'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: AppColors.textOnPrimary,
                ),
                child: const Text('Mở khóa'),
              ),
            ],
          );
        },
      );
      if (!mounted || confirm != true) {
        return;
      }
      final bool ok = await provider.unblockSlot(slot.blockId!);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? 'Đã mở khóa ${slot.courtName} • ${slot.timeLabel}.'
                  : (provider.actionErrorMessage ??
                      'Không thể mở khóa khung giờ.'),
            ),
          ),
        );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.sheetTopBorder,
      ),
      builder: (_) => _SlotDetailSheet(slot: slot),
    );
  }

  @override
  Widget build(BuildContext context) {
    final OwnerScheduleProvider provider =
        context.watch<OwnerScheduleProvider>();
    final OwnerDaySchedule? schedule = provider.schedule;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  bottom: BorderSide(color: AppColors.divider, width: 1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Chế độ Chủ sân',
                    style: AppTextStyles.locationCaption,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: <Widget>[
                      const Expanded(
                        child: Text(
                          'Lịch sân',
                          style: AppTextStyles.screenHeaderTitle,
                        ),
                      ),
                      if (schedule != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: AppRadius.pillBorder,
                          ),
                          child: Text(
                            '${schedule.totalSessionsToday} ca • ${schedule.availableCount} trống',
                            style: AppTextStyles.paymentBadge,
                          ),
                        ),
                    ],
                  ),
                  if (provider.venues.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: provider.venues.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (BuildContext context, int index) {
                          final OwnerVenueOption venue = provider.venues[index];
                          final bool selected =
                              venue.id == provider.selectedVenueId;
                          return ChoiceChip(
                            label: Text(venue.name),
                            selected: selected,
                            selectedColor: AppColors.primaryDark,
                            backgroundColor: AppColors.inputFill,
                            labelStyle: selected
                                ? AppTextStyles.chipActive
                                : AppTextStyles.chipInactive,
                            onSelected: (_) => provider.selectVenue(venue.id),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      IconButton(
                        onPressed: provider.goToPreviousDay,
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                      Text(
                        _formatDateLabel(provider.selectedDate),
                        style: AppTextStyles.locationTitle,
                      ),
                      IconButton(
                        onPressed: provider.goToNextDay,
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: provider.loadSchedule,
                child: _buildBody(provider, schedule),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    OwnerScheduleProvider provider,
    OwnerDaySchedule? schedule,
  ) {
    if (provider.isLoading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: const <Widget>[AppLoadingView(itemCount: 2)],
      );
    }

    if (provider.hasError) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: <Widget>[
          AppErrorView(
            message: provider.errorMessage!,
            onRetry: provider.retry,
          ),
        ],
      );
    }

    if (provider.isEmpty || schedule == null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: const <Widget>[
          AppEmptyView(
            title: 'Chưa có lịch sân',
            message: 'Cụm sân này chưa có khung giờ khả dụng trong ngày.',
            icon: Icons.event_busy_rounded,
          ),
        ],
      );
    }

    final Map<String, List<OwnerScheduleSlot>> byCourt =
        <String, List<OwnerScheduleSlot>>{};
    for (final OwnerScheduleSlot slot in schedule.slots) {
      byCourt.putIfAbsent(slot.courtName, () => <OwnerScheduleSlot>[]).add(slot);
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: <Widget>[
        const Wrap(
          spacing: 10,
          runSpacing: 6,
          children: <Widget>[
            _LegendDot(label: 'Trống', color: AppColors.slotAvailableBorder),
            _LegendDot(label: 'Đang giữ', color: AppColors.slotHeld),
            _LegendDot(label: 'Đã xác nhận', color: AppColors.primaryDark),
            _LegendDot(label: 'Đã check-in', color: AppColors.slotBooked),
            _LegendDot(label: 'Đã khóa', color: AppColors.ownerSlotLockedBorder),
          ],
        ),
        const SizedBox(height: 14),
        ...byCourt.entries.map((MapEntry<String, List<OwnerScheduleSlot>> entry) {
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.cardBorder,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(entry.key, style: AppTextStyles.cardTitle),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: entry.value.map((OwnerScheduleSlot slot) {
                    return _SlotChipTile(
                      slot: slot,
                      onTap: () => _handleSlotTap(provider, slot),
                    );
                  }).toList(growable: false),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.legendLabel),
      ],
    );
  }
}

class _SlotChipTile extends StatelessWidget {
  const _SlotChipTile({
    required this.slot,
    required this.onTap,
  });

  final OwnerScheduleSlot slot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color border, Color fg) = switch (slot.status) {
      OwnerSlotStatus.available => (
          AppColors.slotAvailableBackground,
          AppColors.slotAvailableBorder,
          AppColors.slotAvailableText,
        ),
      OwnerSlotStatus.holding => (
          AppColors.slotHeldBackground,
          AppColors.slotHeld,
          AppColors.slotHeldText,
        ),
      OwnerSlotStatus.confirmed => (
          AppColors.ownerSlotOnlineBackground,
          AppColors.ownerSlotOnlineBorder,
          AppColors.ownerSlotOnlineText,
        ),
      OwnerSlotStatus.checkedIn => (
          AppColors.slotBookedBackground,
          AppColors.slotBookedBorder,
          AppColors.slotBookedText,
        ),
      OwnerSlotStatus.blocked => (
          AppColors.ownerSlotLockedBackground,
          AppColors.ownerSlotLockedBorder,
          AppColors.ownerSlotLockedText,
        ),
    };

    final String? subtitle = slot.displaySubtitle;

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.slotBorder,
        side: BorderSide(color: border, width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 96,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Column(
            children: <Widget>[
              Text(
                slot.timeLabel,
                style: AppTextStyles.ownerSlotTitle.copyWith(color: fg),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle == null || subtitle.isEmpty ? slot.titleLabel : subtitle,
                style: AppTextStyles.ownerSlotSubtitle.copyWith(color: fg),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BlockSlotSheet extends StatefulWidget {
  const _BlockSlotSheet({required this.slot});

  final OwnerScheduleSlot slot;

  @override
  State<_BlockSlotSheet> createState() => _BlockSlotSheetState();
}

class _BlockSlotSheetState extends State<_BlockSlotSheet> {
  final TextEditingController _reasonController =
      TextEditingController(text: 'Khách walk-in');

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: const BoxDecoration(
                  color: AppColors.border,
                  borderRadius: AppRadius.pillBorder,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Khóa khung giờ (${widget.slot.courtName} • ${widget.slot.timeLabel})',
              style: AppTextStyles.sectionTitle,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _reasonController,
              decoration: InputDecoration(
                hintText: 'Lý do khóa (VD: Khách walk-in / Bảo trì)',
                filled: true,
                fillColor: AppColors.inputFill,
                border: OutlineInputBorder(
                  borderRadius: AppRadius.inputBorder,
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () =>
                    Navigator.of(context).pop(_reasonController.text.trim()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: AppColors.textOnPrimary,
                  minimumSize: const Size(double.infinity, 46),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.buttonBorder,
                  ),
                ),
                child: const Text('Xác nhận khóa giờ'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlotDetailSheet extends StatelessWidget {
  const _SlotDetailSheet({required this.slot});

  final OwnerScheduleSlot slot;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: const BoxDecoration(
                  color: AppColors.border,
                  borderRadius: AppRadius.pillBorder,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${slot.courtName} • ${slot.timeLabel}',
              style: AppTextStyles.sectionTitle,
            ),
            const SizedBox(height: 10),
            Text('Trạng thái: ${slot.status.label}',
                style: AppTextStyles.summaryFieldValue),
            if (slot.bookingCode != null) ...<Widget>[
              const SizedBox(height: 6),
              Text('Mã đơn: ${slot.bookingCode}',
                  style: AppTextStyles.cardSubtitle),
            ],
            if (slot.customerName != null &&
                slot.customerName!.isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Text('Khách hàng: ${slot.customerName}',
                  style: AppTextStyles.cardSubtitle),
            ],
            if (slot.customerPhone != null &&
                slot.customerPhone!.isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Text('Số điện thoại: ${slot.customerPhone}',
                  style: AppTextStyles.cardSubtitle),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: AppColors.textOnPrimary,
                  minimumSize: const Size(double.infinity, 44),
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
