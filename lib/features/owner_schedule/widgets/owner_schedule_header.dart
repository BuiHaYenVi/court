import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';

class OwnerScheduleHeader extends StatelessWidget {
  const OwnerScheduleHeader({
    super.key,
    required this.venueName,
    required this.totalSessionsToday,
    required this.availableCount,
    required this.formattedDate,
    required this.onPreviousDate,
    required this.onNextDate,
  });

  final String venueName;
  final int totalSessionsToday;
  final int availableCount;
  final String formattedDate;
  final VoidCallback onPreviousDate;
  final VoidCallback onNextDate;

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
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Chế độ Chủ sân',
                        style: AppTextStyles.locationCaption,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        venueName,
                        style: AppTextStyles.screenHeaderTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: AppRadius.pillBorder,
                  ),
                  child: Text(
                    'Hôm nay: $totalSessionsToday ca • $availableCount trống',
                    style: AppTextStyles.paymentBadge,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: AppRadius.inputBorder,
              ),
              child: Row(
                children: <Widget>[
                  _DateArrowButton(
                    icon: Icons.chevron_left_rounded,
                    onTap: onPreviousDate,
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 15,
                          color: AppColors.primaryDark,
                        ),
                        const SizedBox(width: 7),
                        Flexible(
                          child: Text(
                            formattedDate,
                            style: AppTextStyles.locationTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _DateArrowButton(
                    icon: Icons.chevron_right_rounded,
                    onTap: onNextDate,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateArrowButton extends StatelessWidget {
  const _DateArrowButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.badgeBorder,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            icon,
            size: 20,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
