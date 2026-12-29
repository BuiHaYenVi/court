import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/court_detail_model.dart';

class DatePickerStrip extends StatelessWidget {
  const DatePickerStrip({
    super.key,
    required this.dates,
    required this.selectedDate,
    required this.onDateSelected,
  });

  final List<BookingDateOption> dates;
  final BookingDateOption? selectedDate;
  final ValueChanged<BookingDateOption> onDateSelected;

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
                'Chọn ngày chơi',
                style: AppTextStyles.cardTitle,
              ),
              Text(
                selectedDate?.monthYearLabel ?? '',
                style: AppTextStyles.monthCaption,
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 62,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: dates.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (BuildContext context, int index) {
                final BookingDateOption option = dates[index];
                final bool isSelected = option.id == selectedDate?.id;
                return _DateTile(
                  option: option,
                  isSelected: isSelected,
                  onTap: () => onDateSelected(option),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final BookingDateOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.primaryDark : AppColors.inputFill,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.dateTileBorder,
        side: isSelected
            ? BorderSide.none
            : const BorderSide(color: AppColors.border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 48,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                option.weekdayLabel,
                style: isSelected
                    ? AppTextStyles.dateWeekdayActive
                    : AppTextStyles.dateWeekdayInactive,
              ),
              const SizedBox(height: 3),
              Text(
                option.dayLabel,
                style: isSelected
                    ? AppTextStyles.dateDayActive
                    : AppTextStyles.dateDayInactive,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
