import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/owner_booking_model.dart';

class OwnerBookingFilterBar extends StatelessWidget {
  const OwnerBookingFilterBar({
    super.key,
    required this.selectedFilter,
    required this.filteredCount,
    required this.onFilterSelected,
  });

  final OwnerBookingStatus selectedFilter;
  final int filteredCount;
  final ValueChanged<OwnerBookingStatus> onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: <Widget>[
                const Expanded(
                  child: Text(
                    'Quản lý đơn đặt',
                    style: AppTextStyles.screenHeaderTitle,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: AppRadius.pillBorder,
                  ),
                  child: Text(
                    '$filteredCount đơn',
                    style: AppTextStyles.paymentBadge,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: OwnerBookingStatus.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (BuildContext context, int index) {
                final OwnerBookingStatus status =
                    OwnerBookingStatus.values[index];
                final bool isSelected = status == selectedFilter;
                return _BookingFilterChip(
                  label: status.label,
                  isSelected: isSelected,
                  onTap: () => onFilterSelected(status),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _BookingFilterChip extends StatelessWidget {
  const _BookingFilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.primaryDark : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.chipBorder,
        side: isSelected
            ? BorderSide.none
            : const BorderSide(color: AppColors.border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Center(
            child: Text(
              label,
              style: isSelected
                  ? AppTextStyles.chipActive
                  : AppTextStyles.chipInactive,
            ),
          ),
        ),
      ),
    );
  }
}
