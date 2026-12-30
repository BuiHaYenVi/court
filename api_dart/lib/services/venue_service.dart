import '../repositories/venue_repository.dart';
import '../utils/payout_calculator.dart';
import '../utils/time_validator.dart';

class VenueException implements Exception {
  const VenueException({
    required this.statusCode,
    required this.code,
    required this.message,
  });

  final int statusCode;
  final String code;
  final String message;
}

class VenueService {
  VenueService({required VenueRepository repository})
      : _repository = repository;

  final VenueRepository _repository;

  static final RegExp _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  Future<Map<String, dynamic>> listVenues({
    String? sportType,
    String? query,
    String? city,
    String? sort,
    String? userId,
  }) async {
    final List<VenueRecord> all = await _repository.listVenues(
      sportType: sportType,
      city: city,
      userId: userId,
    );

    final String normalizedQuery = _normalizeVietnamese((query ?? '').trim());
    final List<VenueRecord> filtered = normalizedQuery.isEmpty
        ? List<VenueRecord>.from(all)
        : all.where((VenueRecord venue) {
            final String searchable = _normalizeVietnamese(
              '${venue.name} ${venue.sportType} ${venue.district} ${venue.courtSummary}',
            );
            return searchable.contains(normalizedQuery);
          }).toList();

    switch ((sort ?? '').trim().toLowerCase()) {
      case 'nearest':
        filtered.sort(
          (VenueRecord a, VenueRecord b) =>
              a.distanceKm.compareTo(b.distanceKm),
        );
      case 'lowest_price':
        filtered.sort(
          (VenueRecord a, VenueRecord b) => a.basePrice.compareTo(b.basePrice),
        );
      case 'highest_rating':
        filtered.sort(
          (VenueRecord a, VenueRecord b) => b.rating.compareTo(a.rating),
        );
      default:
        break;
    }

    return <String, dynamic>{
      'venues': filtered.map((VenueRecord v) => v.toSummaryJson()).toList(),
      'total': filtered.length,
    };
  }

  Future<Map<String, dynamic>> getVenueDetail(
    String idOrSlug, {
    String? userId,
  }) async {
    final VenueRecord? venue = await _repository.findVenueByIdOrSlug(
      idOrSlug,
      userId: userId,
    );
    if (venue == null) {
      throw const VenueException(
        statusCode: 404,
        code: 'VENUE_NOT_FOUND',
        message: 'Không tìm thấy thông tin cụm sân.',
      );
    }

    final List<CourtUnitRecord> courts =
        await _repository.listCourtsByVenue(venue.id);
    final List<Map<String, dynamic>> refundPolicies =
        await _repository.listRefundPolicies();

    return <String, dynamic>{
      'venue': venue.toDetailJson(
        courts: courts.map((CourtUnitRecord c) => c.toJson()).toList(),
        refundPolicies: refundPolicies,
        availableDates: _buildAvailableDates(),
      ),
    };
  }

  Future<Map<String, dynamic>> getAvailability({
    required String idOrSlug,
    required String? dateParam,
  }) async {
    final VenueRecord? venue = await _repository.findVenueByIdOrSlug(idOrSlug);
    if (venue == null) {
      throw const VenueException(
        statusCode: 404,
        code: 'VENUE_NOT_FOUND',
        message: 'Không tìm thấy thông tin cụm sân.',
      );
    }

    final String dateId = _resolveDate(dateParam);
    await _repository.releaseExpiredHolds();

    final List<CourtUnitRecord> courts =
        await _repository.listCourtsByVenue(venue.id);
    final List<ActiveSlotRecord> activeSlots =
        await _repository.listActiveBookedSlots(
      venueId: venue.id,
      playDate: dateId,
    );

    final Map<String, ActiveSlotRecord> slotLookup =
        <String, ActiveSlotRecord>{};
    for (final ActiveSlotRecord slot in activeSlots) {
      slotLookup['${slot.courtId}_${slot.startHour}'] = slot;
    }

    final List<String> timeLabels = <String>[];
    for (int hour = venue.openHour; hour < venue.closeHour; hour++) {
      timeLabels.add(_formatHour(hour));
    }

    final List<Map<String, dynamic>> slots = <Map<String, dynamic>>[];
    for (final CourtUnitRecord court in courts) {
      for (int hour = venue.openHour; hour < venue.closeHour; hour++) {
        final String timeLabel = _formatHour(hour);
        final ActiveSlotRecord? active = slotLookup['${court.id}_$hour'];
        final bool isPast = VietnamTime.isPastSlot(dateId, hour);
        final String status = active != null
            ? (active.bookingStatus == 'held' ? 'holding' : 'booked')
            : (isPast ? 'past' : 'available');

        final int slotPrice = resolveSlotPrice(
          basePrice: venue.basePrice,
          startHour: hour,
          peakStartHour: venue.peakStartHour,
          peakPricePerHour: venue.peakPricePerHour,
        );

        slots.add(<String, dynamic>{
          'id': '${dateId}_${court.id}_$hour',
          'courtId': court.id,
          'courtName': court.name,
          'timeLabel': timeLabel,
          'startHour': hour,
          'endHour': hour + 1,
          'price': slotPrice,
          'status': status,
          if (active?.holdExpiresAt != null && status == 'holding')
            'holdExpiresAt': active!.holdExpiresAt!.toUtc().toIso8601String(),
        });
      }
    }

    return <String, dynamic>{
      'venueId': venue.id,
      'venueSlug': venue.slug,
      'date': dateId,
      'pricePerHour': venue.basePrice,
      'courts': courts.map((CourtUnitRecord c) => c.toJson()).toList(),
      'timeLabels': timeLabels,
      'slots': slots,
    };
  }

  Future<Map<String, dynamic>> toggleFavorite({
    required String userId,
    required String idOrSlug,
  }) async {
    final VenueRecord? venue = await _repository.findVenueByIdOrSlug(idOrSlug);
    if (venue == null) {
      throw const VenueException(
        statusCode: 404,
        code: 'VENUE_NOT_FOUND',
        message: 'Không tìm thấy thông tin cụm sân.',
      );
    }

    final bool isFavorite = await _repository.toggleFavorite(
      userId: userId,
      venueId: venue.id,
    );

    return <String, dynamic>{
      'venueId': venue.id,
      'slug': venue.slug,
      'isFavorite': isFavorite,
    };
  }

  String _resolveDate(String? rawDate) {
    final String candidate = (rawDate ?? '').trim();
    if (candidate.isEmpty) {
      return _formatDateId(DateTime.now());
    }
    if (!_datePattern.hasMatch(candidate)) {
      throw const VenueException(
        statusCode: 400,
        code: 'INVALID_DATE',
        message: 'Ngày không hợp lệ. Định dạng đúng là YYYY-MM-DD.',
      );
    }
    final DateTime? parsed = DateTime.tryParse(candidate);
    if (parsed == null) {
      throw const VenueException(
        statusCode: 400,
        code: 'INVALID_DATE',
        message: 'Ngày không tồn tại.',
      );
    }
    return candidate;
  }

  List<Map<String, dynamic>> _buildAvailableDates() {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final List<Map<String, dynamic>> dates = <Map<String, dynamic>>[];

    for (int i = 0; i < 7; i++) {
      final DateTime date = today.add(Duration(days: i));
      dates.add(<String, dynamic>{
        'id': _formatDateId(date),
        'weekdayLabel': _weekdayShortLabel(date.weekday),
        'dayLabel': date.day.toString().padLeft(2, '0'),
        'monthYearLabel': 'Tháng ${date.month}, ${date.year}',
      });
    }
    return dates;
  }

  String _weekdayShortLabel(int weekday) {
    return switch (weekday) {
      DateTime.monday => 'T2',
      DateTime.tuesday => 'T3',
      DateTime.wednesday => 'T4',
      DateTime.thursday => 'T5',
      DateTime.friday => 'T6',
      DateTime.saturday => 'T7',
      _ => 'CN',
    };
  }

  String _formatDateId(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  String _formatHour(int hour) {
    return '${hour.toString().padLeft(2, '0')}:00';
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
