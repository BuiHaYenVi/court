import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

class CourtDetailHeader extends StatelessWidget {
  const CourtDetailHeader({
    super.key,
    required this.imageUrl,
    required this.isFavorite,
    required this.onBackTap,
    required this.onShareTap,
    required this.onFavoriteTap,
    this.height = 236,
  });

  final String imageUrl;
  final bool isFavorite;
  final VoidCallback onBackTap;
  final VoidCallback onShareTap;
  final VoidCallback onFavoriteTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          _buildBannerImage(),
          SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Row(
                  children: <Widget>[
                    _HeaderActionButton(
                      icon: Icons.arrow_back_rounded,
                      iconColor: AppColors.textPrimary,
                      onTap: onBackTap,
                    ),
                    const Spacer(),
                    _HeaderActionButton(
                      icon: Icons.share_outlined,
                      iconColor: AppColors.textPrimary,
                      onTap: onShareTap,
                    ),
                    const SizedBox(width: 10),
                    _HeaderActionButton(
                      icon: isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      iconColor: isFavorite
                          ? AppColors.favoriteActive
                          : AppColors.favoriteInactive,
                      onTap: onFavoriteTap,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerImage() {
    final bool isNetwork = imageUrl.startsWith('http://') ||
        imageUrl.startsWith('https://');
    if (isNetwork) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const _HeaderBannerFallback(),
      );
    }
    return Image.asset(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const _HeaderBannerFallback(),
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  const _HeaderActionButton({
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: AppColors.cardShadow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            size: 20,
            color: iconColor,
          ),
        ),
      ),
    );
  }
}

class _HeaderBannerFallback extends StatelessWidget {
  const _HeaderBannerFallback();

  @override
  Widget build(BuildContext context) {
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
      child: const Center(
        child: Icon(
          Icons.sports_tennis_rounded,
          size: 56,
          color: AppColors.textOnPrimary,
        ),
      ),
    );
  }
}
