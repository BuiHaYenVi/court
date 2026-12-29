import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';

class OwnerStatsHeader extends StatelessWidget {
  const OwnerStatsHeader({
    super.key,
    required this.venueName,
    required this.onSwitchToPlayerTap,
  });

  final String venueName;
  final VoidCallback onSwitchToPlayerTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                venueName,
                style: AppTextStyles.cardSubtitle,
              ),
              const SizedBox(height: 1),
              const Text(
                'Thống kê',
                style: AppTextStyles.screenHeaderTitle,
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Material(
                color: AppColors.primarySoft,
                borderRadius: AppRadius.pillBorder,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onSwitchToPlayerTap,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.swap_horiz_rounded,
                          size: 16,
                          color: AppColors.primaryDark,
                        ),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Chuyển về chế độ Người chơi',
                            style: AppTextStyles.paymentBadge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
