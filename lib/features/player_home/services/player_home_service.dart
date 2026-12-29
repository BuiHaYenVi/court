import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/sport_type.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/court_model.dart';
import '../models/court_sort_option.dart';

class PlayerHomeService {
  PlayerHomeService({
    required this._apiClient,
    this.mockDelay,
    this.simulateError = false,
  });

  final ApiClient _apiClient;
  final Duration? mockDelay;
  final bool simulateError;

  String get courtsEndpointUrl =>
      '${_apiClient.baseUrl}${ApiConstants.venuesEndpoint}';

  Future<List<CourtModel>> fetchCourts({
    SportType sportType = SportType.all,
    String query = '',
    String area = AppConstants.defaultArea,
    CourtSortOption sortBy = CourtSortOption.recommended,
  }) async {
    if (mockDelay != null && mockDelay! > Duration.zero) {
      await Future<void>.delayed(mockDelay!);
    }

    if (simulateError) {
      throw const ApiException(
        message: 'Không thể tải danh sách sân lúc này. Vui lòng thử lại.',
      );
    }

    final Map<String, String> queryParams = <String, String>{};
    if (sportType != SportType.all) {
      queryParams['sport'] = sportType.apiValue;
    }
    if (query.trim().isNotEmpty) {
      queryParams['q'] = query.trim();
    }
    if (area.trim().isNotEmpty) {
      queryParams['city'] = area.trim();
    }
    final String sortParam = _toApiSortValue(sortBy);
    if (sortParam.isNotEmpty) {
      queryParams['sort'] = sortParam;
    }

    final Map<String, dynamic> response = await _apiClient.get(
      ApiConstants.venuesEndpoint,
      queryParameters: queryParams,
    );

    final Object? rawVenues = response['venues'];
    if (rawVenues is! List<Object?>) {
      return const <CourtModel>[];
    }

    final List<CourtModel> courts = rawVenues
        .whereType<Map<String, dynamic>>()
        .map(CourtModel.fromJson)
        .toList(growable: false);
    return List<CourtModel>.unmodifiable(courts);
  }

  Future<List<CourtModel>> fetchFavoriteCourts() async {
    final List<CourtModel> allCourts = await fetchCourts(area: '');
    final List<CourtModel> favorites = allCourts
        .where((CourtModel court) => court.isFavorite)
        .toList(growable: false);
    return List<CourtModel>.unmodifiable(favorites);
  }

  Future<CourtModel> toggleFavorite(String courtId) async {
    final Map<String, dynamic> response = await _apiClient.post(
      ApiConstants.venueFavoriteEndpoint(courtId),
    );
    final bool isFavorite = response['isFavorite'] as bool? ?? false;

    final List<CourtModel> courts = await fetchCourts(area: '');
    for (final CourtModel court in courts) {
      if (court.id == courtId) {
        return court.copyWith(isFavorite: isFavorite);
      }
    }

    throw const ApiException(message: 'Không tìm thấy thông tin sân.');
  }

  String _toApiSortValue(CourtSortOption sortBy) {
    return switch (sortBy) {
      CourtSortOption.recommended => '',
      CourtSortOption.nearest => 'nearest',
      CourtSortOption.lowestPrice => 'lowest_price',
      CourtSortOption.highestRating => 'highest_rating',
    };
  }
}
