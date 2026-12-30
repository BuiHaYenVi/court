import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';

class CancellationPolicyCard extends StatelessWidget {
  const CancellationPolicyCard({
    super.key,
    required this.isExpanded,
    required this.onToggle,
  });

  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onToggle,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.verified_user_outlined,
                      size: 20,
                      color: AppColors.primaryDark,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Chính sách hủy & hoàn tiền',
                        style: AppTextStyles.cardTitle,
                      ),
                    ),
                    AnimatedRotation(
                      turns: isExpanded ? 0 : 0.5,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(
                        Icons.keyboard_arrow_up_rounded,
                        size: 22,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: <Widget>[
                  Divider(height: 1, color: AppColors.divider),
                  SizedBox(height: 12),
                  _PolicyRow(
                    condition: 'Hủy trước 48 giờ trở lên',
                    refundLabel: 'Hoàn 100%',
                    refundStyle: AppTextStyles.policyRefundFull,
                  ),
                  SizedBox(height: 10),
                  _PolicyRow(
                    condition: 'Hủy trước 24 – dưới 48 giờ',
                    refundLabel: 'Hoàn 70%',
                    refundStyle: AppTextStyles.policyRefundPartial,
                  ),
                  SizedBox(height: 10),
                  _PolicyRow(
                    condition: 'Hủy trước 12 – dưới 24 giờ',
                    refundLabel: 'Hoàn 50%',
                    refundStyle: AppTextStyles.policyRefundPartial,
                  ),
                  SizedBox(height: 10),
                  _PolicyRow(
                    condition: 'Hủy trước 6 – dưới 12 giờ',
                    refundLabel: 'Hoàn 30%',
                    refundStyle: AppTextStyles.policyRefundPartial,
                  ),
                  SizedBox(height: 10),
                  _PolicyRow(
                    condition: 'Hủy dưới 6 giờ hoặc no-show',
                    refundLabel: 'Hoàn 0%',
                    refundStyle: AppTextStyles.policyRefundNone,
                  ),
                ],
              ),
            ),
            secondChild: const SizedBox.shrink(),
            crossFadeState: isExpanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }
}

class _PolicyRow extends StatelessWidget {
  const _PolicyRow({
    required this.condition,
    required this.refundLabel,
    required this.refundStyle,
  });

  final String condition;
  final String refundLabel;
  final TextStyle refundStyle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            condition,
            style: AppTextStyles.policyCondition,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          refundLabel,
          style: refundStyle,
        ),
      ],
    );
  }
}
