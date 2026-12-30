import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../models/court_detail_model.dart';

class TimeSlotMatrix extends StatelessWidget {
  const TimeSlotMatrix({
    super.key,
    required this.pricePerHour,
    required this.courtNames,
    required this.timeLabels,
    required this.timeSlots,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
    required this.onSlotTap,
  });

  final int pricePerHour;
  final List<String> courtNames;
  final List<String> timeLabels;
  final List<TimeSlotItem> timeSlots;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;
  final ValueChanged<String> onSlotTap;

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
              const Text(
                'Chọn khung giờ',
                style: AppTextStyles.cardTitle,
              ),
              Text(
                CurrencyFormatter.formatVndPerHourSpaced(pricePerHour),
                style: AppTextStyles.sectionCount,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _StatusLegendRow(),
          const SizedBox(height: 16),
          _buildMatrixBody(),
        ],
      ),
    );
  }

  Widget _buildMatrixBody() {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.6,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }

    if (errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: <Widget>[
            Text(
              errorMessage!,
              style: AppTextStyles.stateMessage,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    if (timeSlots.isEmpty || courtNames.isEmpty || timeLabels.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            'Chưa có khung giờ mở đặt trong ngày này.',
            style: AppTextStyles.stateMessage,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final Map<String, TimeSlotItem> slotLookup = <String, TimeSlotItem>{
      for (final TimeSlotItem item in timeSlots)
        '${item.courtName}_${item.timeLabel}': item,
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const SizedBox(
                width: 52,
                child: Text(
                  'Sân',
                  style: AppTextStyles.matrixHeader,
                ),
              ),
              ...timeLabels.map((String label) {
                return Container(
                  width: 72,
                  margin: const EdgeInsets.only(left: 8),
                  alignment: Alignment.center,
                  child: Text(
                    label,
                    style: AppTextStyles.matrixHeader,
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 10),
          ...courtNames.asMap().entries.map((MapEntry<int, String> entry) {
            final int rowIndex = entry.key;
            final String courtName = entry.value;
            return Padding(
              padding: EdgeInsets.only(
                bottom: rowIndex == courtNames.length - 1 ? 0 : 10,
              ),
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 52,
                    child: Text(
                      courtName,
                      style: AppTextStyles.matrixRowLabel,
                    ),
                  ),
                  ...timeLabels.map((String timeLabel) {
                    final TimeSlotItem? slot =
                        slotLookup['${courtName}_$timeLabel'];
                    if (slot == null) {
                      return const SizedBox(width: 80, height: 38);
                    }
                    return Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: _TimeSlotCell(
                        slot: slot,
                        onTap: slot.status.isSelectable
                            ? () => onSlotTap(slot.id)
                            : null,
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _StatusLegendRow extends StatelessWidget {
  const _StatusLegendRow();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: const <Widget>[
        _LegendItem(
          label: 'Trống',
          fillColor: AppColors.slotAvailableBackground,
          borderColor: AppColors.slotAvailableBorder,
        ),
        _LegendItem(
          label: 'Đang chọn',
          fillColor: AppColors.slotSelectedBackground,
          borderColor: AppColors.slotSelectedBackground,
        ),
        _LegendItem(
          label: 'Đang giữ',
          fillColor: AppColors.slotHeldBackground,
          borderColor: AppColors.slotHeld,
        ),
        _LegendItem(
          label: 'Đã đặt',
          fillColor: AppColors.slotBookedBackground,
          borderColor: AppColors.slotBooked,
        ),
        _LegendItem(
          label: 'Đã qua',
          fillColor: AppColors.inputFill,
          borderColor: AppColors.border,
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.label,
    required this.fillColor,
    required this.borderColor,
  });

  final String label;
  final Color fillColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            color: fillColor,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 1.4),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: AppTextStyles.legendLabel,
        ),
      ],
    );
  }
}

class _TimeSlotCell extends StatelessWidget {
  const _TimeSlotCell({
    required this.slot,
    required this.onTap,
  });

  final TimeSlotItem slot;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = switch (slot.status) {
      SlotStatus.available => AppColors.slotAvailableBackground,
      SlotStatus.selected => AppColors.slotSelectedBackground,
      SlotStatus.holding => AppColors.slotHeldBackground,
      SlotStatus.booked => AppColors.slotBookedBackground,
      SlotStatus.past => AppColors.inputFill,
    };

    final BorderSide borderSide = switch (slot.status) {
      SlotStatus.available => const BorderSide(
          color: AppColors.slotAvailableBorder,
          width: 1.2,
        ),
      SlotStatus.selected => BorderSide.none,
      SlotStatus.holding => const BorderSide(
          color: AppColors.slotHeld,
          width: 1.2,
        ),
      SlotStatus.booked => const BorderSide(
          color: AppColors.slotBookedBorder,
          width: 1.2,
        ),
      SlotStatus.past => const BorderSide(
          color: AppColors.border,
          width: 1,
        ),
    };

    final TextStyle textStyle = switch (slot.status) {
      SlotStatus.available => AppTextStyles.slotCellAvailable,
      SlotStatus.selected => AppTextStyles.slotCellSelected,
      SlotStatus.holding => AppTextStyles.slotCellHolding,
      SlotStatus.booked => AppTextStyles.slotCellBooked,
      SlotStatus.past => AppTextStyles.legendLabel,
    };

    final String label = switch (slot.status) {
      SlotStatus.available || SlotStatus.selected =>
        CurrencyFormatter.formatCompactThousands(slot.price),
      SlotStatus.holding => SlotStatus.holding.label,
      SlotStatus.booked => SlotStatus.booked.label,
      SlotStatus.past => SlotStatus.past.label,
    };

    return Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.slotBorder,
        side: borderSide,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 72,
          height: 38,
          child: Center(
            child: Text(
              label,
              style: textStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}
