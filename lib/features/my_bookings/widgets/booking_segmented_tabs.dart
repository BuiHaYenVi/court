import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/my_booking_model.dart';

class BookingSegmentedTabs extends StatelessWidget {
  const BookingSegmentedTabs({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  final BookingTabStatus selectedTab;
  final ValueChanged<BookingTabStatus> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: AppRadius.inputBorder,
      ),
      child: Row(
        children: BookingTabStatus.values.map((BookingTabStatus tab) {
          final bool isSelected = tab == selectedTab;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTabSelected(tab),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.surface : null,
                  borderRadius: AppRadius.badgeBorder,
                  boxShadow: isSelected
                      ? const <BoxShadow>[
                          BoxShadow(
                            color: AppColors.cardShadow,
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ]
                      : const <BoxShadow>[],
                ),
                alignment: Alignment.center,
                child: Text(
                  tab.label,
                  style: isSelected
                      ? AppTextStyles.segmentActive
                      : AppTextStyles.segmentInactive,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          );
        }).toList(growable: false),
      ),
    );
  }
}
