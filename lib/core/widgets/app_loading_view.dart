import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

class AppLoadingView extends StatelessWidget {
  const AppLoadingView({
    super.key,
    this.itemCount = 3,
  });

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (_, _) => const _LoadingCourtSkeleton(),
    );
  }
}

class _LoadingCourtSkeleton extends StatelessWidget {
  const _LoadingCourtSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Container(
            height: 168,
            decoration: const BoxDecoration(
              color: AppColors.imagePlaceholder,
              borderRadius: AppRadius.cardTopBorder,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Container(
                        height: 18,
                        decoration: const BoxDecoration(
                          color: AppColors.imagePlaceholder,
                          borderRadius: AppRadius.badgeBorder,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      width: 52,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: AppColors.imagePlaceholder,
                        borderRadius: AppRadius.badgeBorder,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: 220,
                  height: 14,
                  decoration: const BoxDecoration(
                    color: AppColors.imagePlaceholder,
                    borderRadius: AppRadius.badgeBorder,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Container(
                      width: 112,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: AppColors.imagePlaceholder,
                        borderRadius: AppRadius.badgeBorder,
                      ),
                    ),
                    Container(
                      width: 104,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.imagePlaceholder,
                        borderRadius: AppRadius.buttonBorder,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
