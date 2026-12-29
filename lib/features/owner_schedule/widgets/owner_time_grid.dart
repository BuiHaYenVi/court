import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/owner_schedule_model.dart';

class OwnerTimeGrid extends StatelessWidget {
  const OwnerTimeGrid({
    super.key,
    required this.timeRangeLabel,
    required this.courtNames,
    required this.timeLabels,
    required this.slots,
    required this.onAvailableSlotTap,
  });

  final String timeRangeLabel;
  final List<String> courtNames;
  final List<String> timeLabels;
  final List<OwnerScheduleSlot> slots;
  final ValueChanged<OwnerScheduleSlot> onAvailableSlotTap;

  @override
  Widget build(BuildContext context) {
    final Map<String, OwnerScheduleSlot> slotMap = <String, OwnerScheduleSlot>{
      for (final OwnerScheduleSlot slot in slots)
        '${slot.timeLabel}_${slot.courtName}': slot,
    };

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
                'Trạng thái sân theo giờ',
                style: AppTextStyles.cardTitle,
              ),
              Text(
                timeRangeLabel,
                style: AppTextStyles.sectionCount,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              const SizedBox(
                width: 46,
                child: Text(
                  'Giờ',
                  style: AppTextStyles.matrixHeader,
                ),
              ),
              ...courtNames.map((String courtName) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      courtName,
                      style: AppTextStyles.matrixRowLabel,
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 10),
          ...timeLabels.asMap().entries.map((MapEntry<int, String> entry) {
            final int rowIndex = entry.key;
            final String timeLabel = entry.value;
            return Padding(
              padding: EdgeInsets.only(
                bottom: rowIndex == timeLabels.length - 1 ? 0 : 10,
              ),
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 46,
                    child: Text(
                      timeLabel,
                      style: AppTextStyles.matrixRowLabel,
                    ),
                  ),
                  ...courtNames.map((String courtName) {
                    final OwnerScheduleSlot? slot =
                        slotMap['${timeLabel}_$courtName'];
                    if (slot == null) {
                      return const Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: SizedBox(height: 54),
                        ),
                      );
                    }
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: _OwnerSlotCell(
                          slot: slot,
                          onTap: slot.status == OwnerSlotStatus.available
                              ? () => onAvailableSlotTap(slot)
                              : null,
                        ),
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

class _OwnerSlotCell extends StatelessWidget {
  const _OwnerSlotCell({
    required this.slot,
    required this.onTap,
  });

  final OwnerScheduleSlot slot;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = switch (slot.status) {
      OwnerSlotStatus.available => AppColors.slotAvailableBackground,
      OwnerSlotStatus.holding => AppColors.slotHeldBackground,
      OwnerSlotStatus.bookedOnline => AppColors.ownerSlotOnlineBackground,
      OwnerSlotStatus.lockedWalkIn => AppColors.ownerSlotLockedBackground,
    };

    final Color borderColor = switch (slot.status) {
      OwnerSlotStatus.available => AppColors.slotAvailableBorder,
      OwnerSlotStatus.holding => AppColors.slotHeld,
      OwnerSlotStatus.bookedOnline => AppColors.ownerSlotOnlineBorder,
      OwnerSlotStatus.lockedWalkIn => AppColors.ownerSlotLockedBorder,
    };

    final Color textColor = switch (slot.status) {
      OwnerSlotStatus.available => AppColors.slotAvailableText,
      OwnerSlotStatus.holding => AppColors.slotHeldText,
      OwnerSlotStatus.bookedOnline => AppColors.ownerSlotOnlineText,
      OwnerSlotStatus.lockedWalkIn => AppColors.ownerSlotLockedText,
    };

    final String? subtitle = slot.displaySubtitle;

    return Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.slotBorder,
        side: BorderSide(color: borderColor, width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 54,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  slot.titleLabel,
                  style: AppTextStyles.ownerSlotTitle.copyWith(
                    color: textColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
                if (subtitle != null && subtitle.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyles.ownerSlotSubtitle.copyWith(
                      color: textColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
