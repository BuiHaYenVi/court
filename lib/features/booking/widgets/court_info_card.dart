import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/court_detail_model.dart';

class CourtInfoCard extends StatelessWidget {
  const CourtInfoCard({
    super.key,
    required this.courtDetail,
  });

  final CourtDetailModel courtDetail;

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
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  courtDetail.name,
                  style: AppTextStyles.detailTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 10),
              Container(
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
                      courtDetail.rating.toStringAsFixed(1),
                      style: AppTextStyles.ratingBadge,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  courtDetail.address,
                  style: AppTextStyles.cardSubtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (courtDetail.amenities.isNotEmpty) ...<Widget>[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: courtDetail.amenities
                  .map(
                    (CourtAmenity amenity) => _AmenityChip(amenity: amenity),
                  )
                  .toList(growable: false),
            ),
          ],
        ],
      ),
    );
  }
}

class _AmenityChip extends StatelessWidget {
  const _AmenityChip({required this.amenity});

  final CourtAmenity amenity;

  @override
  Widget build(BuildContext context) {
    final IconData iconData = switch (amenity) {
      CourtAmenity.parking => Icons.local_parking_rounded,
      CourtAmenity.freeWifi => Icons.wifi_rounded,
      CourtAmenity.drinks => Icons.local_cafe_outlined,
      CourtAmenity.racketRental => Icons.sports_tennis_rounded,
      CourtAmenity.ballRental => Icons.sports_soccer_rounded,
      CourtAmenity.shower => Icons.shower_outlined,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: const BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: AppRadius.badgeBorder,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            iconData,
            size: 14,
            color: AppColors.primaryDark,
          ),
          const SizedBox(width: 5),
          Text(
            amenity.label,
            style: AppTextStyles.amenityChip,
          ),
        ],
      ),
    );
  }
}
