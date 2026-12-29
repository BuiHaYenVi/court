import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/owner_stats_model.dart';

class HourlyOccupancyChart extends StatelessWidget {
  const HourlyOccupancyChart({
    super.key,
    required this.items,
  });

  final List<HourlyOccupancyItem> items;

  static const double _maxBarHeight = 132;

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
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Tỷ lệ lấp đầy theo giờ',
                style: AppTextStyles.cardTitle,
              ),
              Text(
                'Hôm nay',
                style: AppTextStyles.monthCaption,
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Row(
            children: <Widget>[
              _ChartLegendDot(
                color: AppColors.chartPeakBar,
                label: 'Giờ cao điểm',
              ),
              SizedBox(width: 16),
              _ChartLegendDot(
                color: AppColors.chartNormalBar,
                label: 'Giờ bình thường',
              ),
            ],
          ),
          const SizedBox(height: 22),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'Chưa có dữ liệu lấp đầy theo giờ.',
                  style: AppTextStyles.stateMessage,
                ),
              ),
            )
          else
            Column(
              children: <Widget>[
                SizedBox(
                  height: _maxBarHeight + 28,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: items.map((HourlyOccupancyItem item) {
                      final int clamped = item.occupancyPercent.clamp(0, 100);
                      final double barHeight =
                          (clamped / 100) * _maxBarHeight;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: <Widget>[
                              Text(
                                '$clamped%',
                                style: item.isPeakHour
                                    ? AppTextStyles.chartPercentPeak
                                    : AppTextStyles.chartPercentNormal,
                                maxLines: 1,
                              ),
                              const SizedBox(height: 6),
                              Container(
                                height: barHeight < 6 ? 6 : barHeight,
                                decoration: BoxDecoration(
                                  color: item.isPeakHour
                                      ? AppColors.chartPeakBar
                                      : AppColors.chartNormalBar,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(10),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(growable: false),
                  ),
                ),
                const Divider(height: 1, color: AppColors.divider),
                const SizedBox(height: 10),
                Row(
                  children: items.map((HourlyOccupancyItem item) {
                    return Expanded(
                      child: Text(
                        item.timeLabel,
                        style: item.isPeakHour
                            ? AppTextStyles.chartAxisPeak
                            : AppTextStyles.chartAxisNormal,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                      ),
                    );
                  }).toList(growable: false),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ChartLegendDot extends StatelessWidget {
  const _ChartLegendDot({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTextStyles.legendLabel,
        ),
      ],
    );
  }
}
