import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_view.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/screens/login_screen.dart';
import '../../booking/screens/court_detail_screen.dart';
import '../models/court_model.dart';
import '../models/court_sort_option.dart';
import '../providers/player_home_provider.dart';
import '../widgets/court_card.dart';
import '../widgets/home_header_bar.dart';
import '../widgets/home_search_and_filter.dart';

class PlayerHomeScreen extends StatefulWidget {
  const PlayerHomeScreen({super.key});

  @override
  State<PlayerHomeScreen> createState() => _PlayerHomeScreenState();
}

class _PlayerHomeScreenState extends State<PlayerHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<PlayerHomeProvider>().initialize();
    });
  }

  Future<void> _openAreaPicker(PlayerHomeProvider provider) async {
    final String? selectedArea = await showModalBottomSheet<String>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: AppColors.border,
                      borderRadius: AppRadius.pillBorder,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Chọn khu vực',
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: 12),
                ...AppConstants.supportedAreas.map((String area) {
                  final bool isCurrent = area == provider.currentArea;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.inputBorder,
                    ),
                    leading: Icon(
                      Icons.location_on_rounded,
                      color: isCurrent
                          ? AppColors.primaryDark
                          : AppColors.textSecondary,
                    ),
                    title: Text(
                      area,
                      style: isCurrent
                          ? AppTextStyles.locationTitle
                          : AppTextStyles.searchInput,
                    ),
                    trailing: isCurrent
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primary,
                          )
                        : null,
                    onTap: () => Navigator.of(sheetContext).pop(area),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || selectedArea == null) {
      return;
    }
    await provider.selectArea(selectedArea);
  }

  Future<void> _openSortPicker(PlayerHomeProvider provider) async {
    final CourtSortOption? selectedOption =
        await showModalBottomSheet<CourtSortOption>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: AppColors.border,
                      borderRadius: AppRadius.pillBorder,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Sắp xếp danh sách sân',
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: 12),
                ...CourtSortOption.values.map((CourtSortOption option) {
                  final bool isCurrent = option == provider.sortOption;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.inputBorder,
                    ),
                    title: Text(
                      option.label,
                      style: isCurrent
                          ? AppTextStyles.locationTitle
                          : AppTextStyles.searchInput,
                    ),
                    trailing: isCurrent
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primary,
                          )
                        : null,
                    onTap: () => Navigator.of(sheetContext).pop(option),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || selectedOption == null) {
      return;
    }
    await provider.selectSortOption(selectedOption);
  }

  void _handleNotificationTap(PlayerHomeProvider provider) {
    provider.markNotificationsRead();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Chào mừng bạn! Đã cập nhật ưu đãi giờ vàng hôm nay.'),
        ),
      );
  }

  void _openCourtDetail(CourtModel court) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CourtDetailScreen(courtId: court.id),
      ),
    );
  }

  Future<void> _handleFavoriteTap(
    PlayerHomeProvider provider,
    CourtModel court,
  ) async {
    final AuthProvider authProvider = context.read<AuthProvider>();
    if (authProvider.isGuest) {
      final bool loggedIn = await LoginScreen.show(context);
      if (!mounted || !loggedIn) {
        return;
      }
      if (context.read<AuthProvider>().isOwner) {
        return;
      }
      await provider.loadCourts();
      if (!mounted) {
        return;
      }
    }
    await provider.toggleFavorite(court.id);
  }

  @override
  Widget build(BuildContext context) {
    final PlayerHomeProvider provider = context.watch<PlayerHomeProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  bottom: BorderSide(color: AppColors.divider, width: 1),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  HomeHeaderBar(
                    currentArea: provider.currentArea,
                    hasUnreadNotifications: provider.hasUnreadNotifications,
                    onAreaTap: () => _openAreaPicker(provider),
                    onNotificationTap: () => _handleNotificationTap(provider),
                  ),
                  HomeSearchAndFilter(
                    searchQuery: provider.searchQuery,
                    selectedSport: provider.selectedSport,
                    hasActiveSort:
                        provider.sortOption != CourtSortOption.recommended,
                    onSearchChanged: provider.updateSearchQuery,
                    onSportSelected: provider.selectSport,
                    onFilterTap: () => _openSortPicker(provider),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: provider.loadCourts,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: <Widget>[
                        const Expanded(
                          child: Text(
                            'Sân nổi bật gần bạn',
                            style: AppTextStyles.sectionTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (!provider.isLoading && !provider.hasError)
                          Text(
                            '${provider.courts.length} cụm sân',
                            style: AppTextStyles.sectionCount,
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _buildContent(provider),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(PlayerHomeProvider provider) {
    if (provider.isLoading) {
      return const AppLoadingView();
    }

    if (provider.hasError) {
      return AppErrorView(
        message: provider.errorMessage!,
        onRetry: provider.retry,
      );
    }

    if (provider.isEmpty) {
      return AppEmptyView(
        title: 'Không tìm thấy cụm sân phù hợp',
        message:
            'Hãy thử thay đổi từ khóa tìm kiếm hoặc chọn bộ lọc môn thể thao khác.',
        icon: Icons.search_off_rounded,
        actionLabel: provider.hasActiveFilters ? 'Đặt lại bộ lọc' : null,
        onAction: provider.hasActiveFilters ? provider.resetFilters : null,
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.courts.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (BuildContext context, int index) {
        final CourtModel court = provider.courts[index];
        return CourtCard(
          court: court,
          onFavoriteTap: () => _handleFavoriteTap(provider, court),
          onCardTap: () => _openCourtDetail(court),
          onBookTap: () => _openCourtDetail(court),
        );
      },
    );
  }
}
