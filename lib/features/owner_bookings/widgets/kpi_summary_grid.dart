import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../models/owner_stats_model.dart';

class KpiSummaryGrid extends StatelessWidget {
  const KpiSummaryGrid({
    super.key,
    required this.stats,
  });

  final OwnerDashboardStats stats;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _KpiCard(
                  title: 'Doanh thu hôm nay',
                  value: CurrencyFormatter.formatVnd(stats.todayRevenue),
                  valueStyle: AppTextStyles.kpiValuePrimary,
                  footer: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: AppRadius.badgeBorder,
                    ),
                    child: Text(
                      stats.revenueGrowthLabel,
                      style: AppTextStyles.paymentBadge,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiCard(
                  title: 'Tiền cọc đã thu',
                  value: CurrencyFormatter.formatVnd(stats.collectedDeposit),
                  valueStyle: AppTextStyles.kpiValueNeutral,
                  footer: const Text(
                    'VietQR tự động',
                    style: AppTextStyles.cardSubtitle,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _KpiCard(
                  title: 'Tổng ca đặt',
                  value: '${stats.totalBookings} ca',
                  valueStyle: AppTextStyles.kpiValueNeutral,
                  footer: Text(
                    stats.courtCapacityLabel,
                    style: AppTextStyles.cardSubtitle,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiCard(
                  title: 'Ca hủy / No-show',
                  value: '${stats.cancelledOrNoShow} ca',
                  valueStyle: AppTextStyles.kpiValueDanger,
                  footer: Text(
                    stats.cancelRateLabel,
                    style: AppTextStyles.cardSubtitle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.valueStyle,
    required this.footer,
  });

  final String title;
  final String value;
  final TextStyle valueStyle;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return Container(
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            title,
            style: AppTextStyles.kpiTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: valueStyle,
              maxLines: 1,
            ),
          ),
          const SizedBox(height: 10),
          footer,
        ],
      ),
    );
  }
}
