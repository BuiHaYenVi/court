import '../repositories/partner_repository.dart';

class PartnerApiException implements Exception {
  const PartnerApiException({
    required this.statusCode,
    required this.code,
    required this.message,
  });

  final int statusCode;
  final String code;
  final String message;
}

class PartnerService {
  PartnerService({required PartnerRepository repository})
      : _repository = repository;

  final PartnerRepository _repository;

  Future<Map<String, dynamic>> submitRequest({
    required String userId,
    required Map<String, dynamic> body,
  }) async {
    final String venueName = ((body['venueName'] as String?) ?? '').trim();
    final String sportType =
        ((body['sportType'] as String?) ?? 'badminton').trim().toLowerCase();
    final String district = ((body['district'] as String?) ?? '').trim();
    final String city =
        ((body['city'] as String?) ?? 'TP. Hồ Chí Minh').trim();
    final String address = ((body['address'] as String?) ?? '').trim();
    final int basePrice = (body['basePrice'] as num?)?.toInt() ?? 0;
    final int? peakStartHour = (body['peakStartHour'] as num?)?.toInt();
    final int? peakPricePerHour = (body['peakPricePerHour'] as num?)?.toInt();
    final int openHour = (body['openHour'] as num?)?.toInt() ?? 6;
    final int closeHour = (body['closeHour'] as num?)?.toInt() ?? 22;
    final String bankCode = ((body['bankCode'] as String?) ?? '').trim();
    final String bankAccountNo =
        ((body['bankAccountNo'] as String?) ?? '').trim();
    final String bankAccountName =
        ((body['bankAccountName'] as String?) ?? '').trim();

    if (venueName.isEmpty || address.isEmpty || district.isEmpty) {
      throw const PartnerApiException(
        statusCode: 400,
        code: 'MISSING_VENUE_INFO',
        message: 'Vui lòng nhập đầy đủ tên sân, quận/huyện và địa chỉ.',
      );
    }
    if (!const <String>['badminton', 'pickleball', 'football']
        .contains(sportType)) {
      throw const PartnerApiException(
        statusCode: 400,
        code: 'INVALID_SPORT_TYPE',
        message: 'Môn thể thao không hợp lệ.',
      );
    }
    if (basePrice <= 0) {
      throw const PartnerApiException(
        statusCode: 400,
        code: 'INVALID_PRICE',
        message: 'Giá sân cơ bản phải lớn hơn 0.',
      );
    }
    if (openHour < 0 || closeHour > 24 || closeHour <= openHour) {
      throw const PartnerApiException(
        statusCode: 400,
        code: 'INVALID_HOURS',
        message: 'Giờ mở/đóng cửa không hợp lệ.',
      );
    }

    final Map<String, dynamic> created = await _repository.createRequest(
      userId: userId,
      venueName: venueName,
      sportType: sportType,
      district: district,
      city: city,
      address: address,
      basePrice: basePrice,
      peakStartHour: peakStartHour,
      peakPricePerHour: peakPricePerHour,
      openHour: openHour,
      closeHour: closeHour,
      bankCode: bankCode,
      bankAccountNo: bankAccountNo,
      bankAccountName: bankAccountName,
    );

    return <String, dynamic>{'request': created};
  }

  Future<Map<String, dynamic>> listMyRequests(String userId) async {
    final List<Map<String, dynamic>> requests =
        await _repository.listMyRequests(userId);
    return <String, dynamic>{
      'requests': requests,
      'total': requests.length,
    };
  }
}
