import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';

class NotificationSettingsCard extends StatelessWidget {
  const NotificationSettingsCard({
    super.key,
    required this.remindBeforeOneHour,
    required this.goldenHourOffers,
    required this.onRemindChanged,
    required this.onGoldenHourChanged,
  });

  final bool remindBeforeOneHour;
  final bool goldenHourOffers;
  final ValueChanged<bool> onRemindChanged;
  final ValueChanged<bool> onGoldenHourChanged;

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
          const Text(
            'Cài đặt thông báo',
            style: AppTextStyles.cardTitle,
          ),
          const SizedBox(height: 12),
          _NotificationSwitchRow(
            icon: Icons.notifications_none_rounded,
            title: 'Nhắc lịch trước 1 giờ',
            subtitle: 'Gửi thông báo đẩy trước giờ chơi',
            value: remindBeforeOneHour,
            onChanged: onRemindChanged,
          ),
          const Divider(height: 22, color: AppColors.divider),
          _NotificationSwitchRow(
            icon: Icons.local_offer_outlined,
            title: 'Ưu đãi khung giờ vàng',
            subtitle: 'Nhận mã giảm giá từ sân yêu thích',
            value: goldenHourOffers,
            onChanged: onGoldenHourChanged,
          ),
        ],
      ),
    );
  }
}

class _NotificationSwitchRow extends StatelessWidget {
  const _NotificationSwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(
          icon,
          size: 20,
          color: AppColors.primaryDark,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: AppTextStyles.summaryFieldValue,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTextStyles.priceCaption,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.surface,
          activeTrackColor: AppColors.primaryDark,
          inactiveThumbColor: AppColors.surface,
          inactiveTrackColor: AppColors.border,
          trackOutlineColor:
              const WidgetStatePropertyAll<Color>(AppColors.transparent),
        ),
      ],
    );
  }
}
