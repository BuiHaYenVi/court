import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../player_home/models/court_model.dart';

class FavoriteCourtsPreviewCard extends StatelessWidget {
  const FavoriteCourtsPreviewCard({
    super.key,
    required this.favoriteCourts,
    required this.onCourtTap,
  });

  final List<CourtModel> favoriteCourts;
  final ValueChanged<CourtModel> onCourtTap;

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
                'Sân yêu thích đã lưu',
                style: AppTextStyles.cardTitle,
              ),
              Text(
                '${favoriteCourts.length} sân',
                style: AppTextStyles.monthCaption,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (favoriteCourts.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              decoration: const BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: AppRadius.inputBorder,
              ),
              child: const Text(
                'Chưa có sân yêu thích nào. Nhấn biểu tượng trái tim để lưu nhanh.',
                style: AppTextStyles.priceCaption,
                textAlign: TextAlign.center,
              ),
            )
          else
            Column(
              children: favoriteCourts
                  .asMap()
                  .entries
                  .map((MapEntry<int, CourtModel> entry) {
                final int index = entry.key;
                final CourtModel court = entry.value;
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == favoriteCourts.length - 1 ? 0 : 10,
                  ),
                  child: _FavoriteCourtRow(
                    court: court,
                    onTap: () => onCourtTap(court),
                  ),
                );
              }).toList(growable: false),
            ),
        ],
      ),
    );
  }
}

class _FavoriteCourtRow extends StatelessWidget {
  const _FavoriteCourtRow({
    required this.court,
    required this.onTap,
  });

  final CourtModel court;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String subtitle =
        '${court.district} • Từ ${CurrencyFormatter.formatVndPerHour(court.pricePerHour)}';

    return Material(
      color: AppColors.inputFill,
      borderRadius: AppRadius.inputBorder,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: AppRadius.badgeBorder,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: _buildThumbnail(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      court.name,
                      style: AppTextStyles.summaryFieldValue,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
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
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    final bool isNetwork = court.imageUrl.startsWith('http://') ||
        court.imageUrl.startsWith('https://');
    if (isNetwork) {
      return Image.network(
        court.imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const _ThumbnailFallback(),
      );
    }
    return Image.asset(
      court.imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const _ThumbnailFallback(),
    );
  }
}

class _ThumbnailFallback extends StatelessWidget {
  const _ThumbnailFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primarySoft,
      alignment: Alignment.center,
      child: const Icon(
        Icons.sports_tennis_rounded,
        size: 22,
        color: AppColors.primaryDark,
      ),
    );
  }
}
