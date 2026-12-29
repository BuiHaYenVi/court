import 'package:material_ui/material_ui.dart';

import '../../../core/constants/sport_type.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';

class HomeSearchAndFilter extends StatefulWidget {
  const HomeSearchAndFilter({
    super.key,
    required this.searchQuery,
    required this.selectedSport,
    required this.hasActiveSort,
    required this.onSearchChanged,
    required this.onSportSelected,
    required this.onFilterTap,
  });

  final String searchQuery;
  final SportType selectedSport;
  final bool hasActiveSort;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<SportType> onSportSelected;
  final VoidCallback onFilterTap;

  @override
  State<HomeSearchAndFilter> createState() => _HomeSearchAndFilterState();
}

class _HomeSearchAndFilterState extends State<HomeSearchAndFilter> {
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.searchQuery);
    _searchFocusNode = FocusNode();
  }

  @override
  void didUpdateWidget(covariant HomeSearchAndFilter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != _searchController.text &&
        widget.searchQuery.isEmpty) {
      _searchController.clear();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            height: 46,
            decoration: const BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: AppRadius.inputBorder,
            ),
            child: Row(
              children: <Widget>[
                const SizedBox(width: 14),
                const Icon(
                  Icons.search_rounded,
                  color: AppColors.textMuted,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    onChanged: (String value) {
                      setState(() {});
                      widget.onSearchChanged(value);
                    },
                    textInputAction: TextInputAction.search,
                    style: AppTextStyles.searchInput,
                    decoration: const InputDecoration(
                      hintText: 'Tìm sân cầu lông, pickleball...',
                      hintStyle: AppTextStyles.searchHint,
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                if (_searchController.text.isNotEmpty)
                  IconButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                      widget.onSearchChanged('');
                    },
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Material(
                    color: AppColors.surface,
                    borderRadius: AppRadius.badgeBorder,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: widget.onFilterTap,
                      child: SizedBox(
                        width: 34,
                        height: 34,
                        child: Stack(
                          alignment: Alignment.center,
                          children: <Widget>[
                            const Icon(
                              Icons.tune_rounded,
                              size: 18,
                              color: AppColors.textPrimary,
                            ),
                            if (widget.hasActiveSort)
                              Positioned(
                                top: 6,
                                right: 6,
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: SportType.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (BuildContext context, int index) {
              final SportType sport = SportType.values[index];
              final bool isSelected = sport == widget.selectedSport;
              return _SportFilterChip(
                label: sport.label,
                isSelected: isSelected,
                onTap: () => widget.onSportSelected(sport),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _SportFilterChip extends StatelessWidget {
  const _SportFilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.primaryDark : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.chipBorder,
        side: isSelected
            ? BorderSide.none
            : const BorderSide(color: AppColors.border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Center(
            child: Text(
              label,
              style: isSelected
                  ? AppTextStyles.chipActive
                  : AppTextStyles.chipInactive,
            ),
          ),
        ),
      ),
    );
  }
}
