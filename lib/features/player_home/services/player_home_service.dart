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
    Duration? mockDelay,
    this.simulateError = false,
  }) : _mockDelay = mockDelay ?? AppConstants.mockApiDelay;

  final ApiClient _apiClient;
  final Duration _mockDelay;
  final bool simulateError;

  final List<CourtModel> _mockCourts = <CourtModel>[
    const CourtModel(
      id: 'court_phu_tho_arena',
      name: 'Sân Cầu Lông Phú Thọ Arena',
      sportType: SportType.badminton,
      district: 'Quận 11',
      distanceKm: 1.2,
      courtSummary: '8 sân thảm Yonex',
      rating: 4.9,
      pricePerHour: 110000,
      imageUrl: ApiConstants.badmintonCourtImage,
      isFavorite: true,
    ),
    const CourtModel(
      id: 'court_thao_dien_hub',
      name: 'CLB Pickleball Thảo Điền Hub',
      sportType: SportType.pickleball,
      district: 'TP. Thủ Đức',
      distanceKm: 2.4,
      courtSummary: '6 sân mái che',
      rating: 4.8,
      pricePerHour: 160000,
      imageUrl: ApiConstants.pickleballCourtImage,
      isFavorite: true,
    ),
    const CourtModel(
      id: 'court_saigon_star',
      name: 'Sân Bóng Đá Saigon Star',
      sportType: SportType.football,
      district: 'Quận 7',
      distanceKm: 3.1,
      courtSummary: 'Sân 5 & sân 7 người',
      rating: 4.7,
      pricePerHour: 320000,
      imageUrl: ApiConstants.footballCourtImage,
      isFavorite: false,
    ),
  ];

  String get courtsEndpointUrl => '${_apiClient.baseUrl}${ApiConstants.courtsEndpoint}';

  Future<List<CourtModel>> fetchCourts({
    SportType sportType = SportType.all,
    String query = '',
    String area = AppConstants.defaultArea,
    CourtSortOption sortBy = CourtSortOption.recommended,
  }) async {
    await Future<void>.delayed(_mockDelay);

    if (simulateError) {
      throw const ApiException(
        message: 'Không thể tải danh sách sân lúc này. Vui lòng thử lại.',
      );
    }

    if (area.trim().isEmpty) {
      return const <CourtModel>[];
    }

    final String normalizedQuery = _normalizeVietnamese(query.trim());
    final List<CourtModel> filtered = _mockCourts.where((CourtModel court) {
      final bool matchesSport =
          sportType == SportType.all || court.sportType == sportType;
      if (!matchesSport) {
        return false;
      }
      if (normalizedQuery.isEmpty) {
        return true;
      }
      final String searchable = _normalizeVietnamese(
        '${court.name} ${court.sportType.label} ${court.district} ${court.courtSummary}',
      );
      return searchable.contains(normalizedQuery);
    }).toList();

    switch (sortBy) {
      case CourtSortOption.recommended:
        break;
      case CourtSortOption.nearest:
        filtered.sort(
          (CourtModel a, CourtModel b) => a.distanceKm.compareTo(b.distanceKm),
        );
      case CourtSortOption.lowestPrice:
        filtered.sort(
          (CourtModel a, CourtModel b) => a.pricePerHour.compareTo(b.pricePerHour),
        );
      case CourtSortOption.highestRating:
        filtered.sort(
          (CourtModel a, CourtModel b) => b.rating.compareTo(a.rating),
        );
    }

    return List<CourtModel>.unmodifiable(filtered);
  }

  Future<List<CourtModel>> fetchFavoriteCourts() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final List<CourtModel> favorites = _mockCourts
        .where((CourtModel court) => court.isFavorite)
        .toList();
    favorites.sort((CourtModel a, CourtModel b) {
      if (a.id == 'court_thao_dien_hub') {
        return -1;
      }
      if (b.id == 'court_thao_dien_hub') {
        return 1;
      }
      return 0;
    });
    return List<CourtModel>.unmodifiable(favorites);
  }

  Future<CourtModel> toggleFavorite(String courtId) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));

    final int index = _mockCourts.indexWhere((CourtModel c) => c.id == courtId);
    if (index == -1) {
      throw const ApiException(message: 'Không tìm thấy thông tin sân.');
    }

    final CourtModel updated = _mockCourts[index].copyWith(
      isFavorite: !_mockCourts[index].isFavorite,
    );
    _mockCourts[index] = updated;
    return updated;
  }

  String _normalizeVietnamese(String input) {
    final String lower = input.toLowerCase();
    const Map<String, String> replacements = <String, String>{
      'à': 'a',
      'á': 'a',
      'ạ': 'a',
      'ả': 'a',
      'ã': 'a',
      'â': 'a',
      'ầ': 'a',
      'ấ': 'a',
      'ậ': 'a',
      'ẩ': 'a',
      'ẫ': 'a',
      'ă': 'a',
      'ằ': 'a',
      'ắ': 'a',
      'ặ': 'a',
      'ẳ': 'a',
      'ẵ': 'a',
      'è': 'e',
      'é': 'e',
      'ẹ': 'e',
      'ẻ': 'e',
      'ẽ': 'e',
      'ê': 'e',
      'ề': 'e',
      'ế': 'e',
      'ệ': 'e',
      'ể': 'e',
      'ễ': 'e',
      'ì': 'i',
      'í': 'i',
      'ị': 'i',
      'ỉ': 'i',
      'ĩ': 'i',
      'ò': 'o',
      'ó': 'o',
      'ọ': 'o',
      'ỏ': 'o',
      'õ': 'o',
      'ô': 'o',
      'ồ': 'o',
      'ố': 'o',
      'ộ': 'o',
      'ổ': 'o',
      'ỗ': 'o',
      'ơ': 'o',
      'ờ': 'o',
      'ớ': 'o',
      'ợ': 'o',
      'ở': 'o',
      'ỡ': 'o',
      'ù': 'u',
      'ú': 'u',
      'ụ': 'u',
      'ủ': 'u',
      'ũ': 'u',
      'ư': 'u',
      'ừ': 'u',
      'ứ': 'u',
      'ự': 'u',
      'ử': 'u',
      'ữ': 'u',
      'ỳ': 'y',
      'ý': 'y',
      'ỵ': 'y',
      'ỷ': 'y',
      'ỹ': 'y',
      'đ': 'd',
    };

    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < lower.length; i++) {
      final String char = lower[i];
      buffer.write(replacements[char] ?? char);
    }
    return buffer.toString();
  }
}
