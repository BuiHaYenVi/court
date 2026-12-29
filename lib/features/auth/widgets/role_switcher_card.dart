import 'package:material_ui/material_ui.dart';

import '../../../core/constants/user_role.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';

class RoleSwitcherCard extends StatelessWidget {
  const RoleSwitcherCard({
    super.key,
    required this.currentRole,
    required this.onSwitchTap,
  });

  final UserRole currentRole;
  final VoidCallback onSwitchTap;

  @override
  Widget build(BuildContext context) {
    final bool isPlayer = currentRole == UserRole.player;
    final String title = isPlayer
        ? 'Chuyển sang chế độ Chủ sân'
        : 'Chuyển sang chế độ Người chơi';
    final String subtitle = isPlayer
        ? 'Quản lý lịch đặt, giá sân & doanh thu'
        : 'Tìm sân gần bạn & đặt lịch nhanh chóng';
    final IconData leadingIcon = isPlayer
        ? Icons.calendar_month_outlined
        : Icons.sports_tennis_rounded;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(
          color: AppColors.primary,
          width: 1.2,
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onSwitchTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryDark,
                    borderRadius: AppRadius.inputBorder,
                  ),
                  child: Icon(
                    leadingIcon,
                    size: 22,
                    color: AppColors.textOnPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: AppTextStyles.cardTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: AppTextStyles.priceCaption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.swap_horiz_rounded,
                  size: 22,
                  color: AppColors.primaryDark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
