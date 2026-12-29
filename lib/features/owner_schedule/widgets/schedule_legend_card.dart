import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/owner_schedule_model.dart';

class ScheduleLegendCard extends StatelessWidget {
  const ScheduleLegendCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
      child: Wrap(
        spacing: 14,
        runSpacing: 8,
        children: <Widget>[
          _LegendChip(
            label: OwnerSlotStatus.available.label,
            fillColor: AppColors.slotAvailableBackground,
            borderColor: AppColors.slotAvailableBorder,
          ),
          _LegendChip(
            label: OwnerSlotStatus.holding.label,
            fillColor: AppColors.slotHeldBackground,
            borderColor: AppColors.slotHeld,
          ),
          _LegendChip(
            label: OwnerSlotStatus.bookedOnline.label,
            fillColor: AppColors.ownerSlotOnlineBackground,
            borderColor: AppColors.ownerSlotOnlineBorder,
          ),
          _LegendChip(
            label: OwnerSlotStatus.lockedWalkIn.label,
            fillColor: AppColors.ownerSlotLockedBackground,
            borderColor: AppColors.ownerSlotLockedBorder,
          ),
        ],
      ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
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
            border: Border.all(color: borderColor, width: 1.5),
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
