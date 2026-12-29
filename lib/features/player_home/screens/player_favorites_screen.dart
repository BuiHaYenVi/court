import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../booking/screens/court_detail_screen.dart';
import '../models/court_model.dart';
import '../providers/player_home_provider.dart';
import '../widgets/court_card.dart';

class PlayerFavoritesScreen extends StatelessWidget {
  const PlayerFavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PlayerHomeProvider provider = context.watch<PlayerHomeProvider>();
    final List<CourtModel> favorites = provider.favoriteCourts;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Sân yêu thích', style: AppTextStyles.sectionTitle),
        backgroundColor: AppColors.surface,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.divider),
        ),
      ),
      body: favorites.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: AppEmptyView(
                  title: 'Chưa có sân yêu thích',
                  message:
                      'Nhấn biểu tượng trái tim trên các cụm sân để lưu lại và đặt nhanh lần sau.',
                  icon: Icons.favorite_border_rounded,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              itemCount: favorites.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (BuildContext context, int index) {
                final CourtModel court = favorites[index];
                return CourtCard(
                  court: court,
                  onFavoriteTap: () => provider.toggleFavorite(court.id),
                  onCardTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CourtDetailScreen(courtId: court.id),
                      ),
                    );
                  },
                  onBookTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CourtDetailScreen(courtId: court.id),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
