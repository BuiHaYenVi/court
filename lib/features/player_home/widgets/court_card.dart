import 'package:material_ui/material_ui.dart';

import '../../../core/constants/sport_type.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../models/court_model.dart';

class CourtCard extends StatelessWidget {
  const CourtCard({
    super.key,
    required this.court,
    required this.onFavoriteTap,
    required this.onBookTap,
    this.onCardTap,
  });

  final CourtModel court;
  final VoidCallback onFavoriteTap;
  final VoidCallback onBookTap;
  final VoidCallback? onCardTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onCardTap ?? onBookTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _CourtBannerImage(
                court: court,
                onFavoriteTap: onFavoriteTap,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            court.name,
                            style: AppTextStyles.cardTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _RatingBadge(rating: court.rating),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.near_me_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            court.formattedSubtitle,
                            style: AppTextStyles.cardSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Text(
                                'Giá chỉ từ',
                                style: AppTextStyles.priceCaption,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                CurrencyFormatter.formatVndPerHour(
                                  court.pricePerHour,
                                ),
                                style: AppTextStyles.priceValue,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: onBookTap,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryDark,
                            foregroundColor: AppColors.textOnPrimary,
                            elevation: 0,
                            minimumSize: const Size(106, 40),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppRadius.buttonBorder,
                            ),
                            textStyle: AppTextStyles.primaryButton,
                          ),
                          child: const Text('Đặt ngay'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CourtBannerImage extends StatelessWidget {
  const _CourtBannerImage({
    required this.court,
    required this.onFavoriteTap,
  });

  final CourtModel court;
  final VoidCallback onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 168,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          _buildImage(),
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: const BoxDecoration(
                color: AppColors.badgeOverlay,
                borderRadius: AppRadius.pillBorder,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.cardShadow,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                court.sportType.label,
                style: AppTextStyles.sportBadge,
              ),
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Material(
              color: AppColors.surface,
              shape: const CircleBorder(),
              elevation: 2,
              shadowColor: AppColors.cardShadow,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onFavoriteTap,
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: Icon(
                    court.isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 19,
                    color: court.isFavorite
                        ? AppColors.favoriteActive
                        : AppColors.favoriteInactive,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    final bool isNetwork = court.imageUrl.startsWith('http://') ||
        court.imageUrl.startsWith('https://');
    if (isNetwork) {
      return Image.network(
        court.imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _BannerFallback(sportType: court.sportType),
      );
    }
    return Image.asset(
      court.imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _BannerFallback(sportType: court.sportType),
    );
  }
}

class _BannerFallback extends StatelessWidget {
  const _BannerFallback({required this.sportType});

  final SportType sportType;

  @override
  Widget build(BuildContext context) {
    final IconData iconData = switch (sportType) {
      SportType.badminton => Icons.sports_tennis_rounded,
      SportType.pickleball => Icons.sports_cricket_rounded,
      SportType.football => Icons.sports_soccer_rounded,
      SportType.all => Icons.stadium_rounded,
    };

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            AppColors.primaryDark,
            AppColors.primary,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          iconData,
          size: 48,
          color: AppColors.textOnPrimary,
        ),
      ),
    );
  }
}

class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: const BoxDecoration(
        color: AppColors.ratingBackground,
        borderRadius: AppRadius.badgeBorder,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.star_rounded,
            size: 14,
            color: AppColors.ratingStar,
          ),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: AppTextStyles.ratingBadge,
          ),
        ],
      ),
    );
  }
}
