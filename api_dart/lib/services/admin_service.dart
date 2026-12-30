import '../repositories/admin_repository.dart';

class AdminApiException implements Exception {
  const AdminApiException({
    required this.statusCode,
    required this.code,
    required this.message,
  });

  final int statusCode;
  final String code;
  final String message;
}

class AdminService {
  AdminService({required AdminRepository repository})
      : _repository = repository;

  final AdminRepository _repository;

  Future<Map<String, dynamic>> listPartnerRequests(String? status) async {
    final List<Map<String, dynamic>> requests =
        await _repository.listPartnerRequests(statusFilter: status ?? 'all');
    return <String, dynamic>{
      'requests': requests,
      'total': requests.length,
    };
  }

  Future<Map<String, dynamic>> approvePartnerRequest({
    required String requestId,
    required String adminId,
  }) async {
    try {
      return await _repository.approvePartnerRequest(
        requestId: requestId,
        adminId: adminId,
      );
    } on AdminNotFoundException catch (error) {
      throw AdminApiException(
        statusCode: 404,
        code: 'REQUEST_NOT_FOUND',
        message: error.message,
      );
    } on AdminConflictException catch (error) {
      throw AdminApiException(
        statusCode: 409,
        code: 'REQUEST_ALREADY_PROCESSED',
        message: error.message,
      );
    }
  }

  Future<Map<String, dynamic>> rejectPartnerRequest({
    required String requestId,
    required String adminId,
    required String reason,
  }) async {
    try {
      return await _repository.rejectPartnerRequest(
        requestId: requestId,
        adminId: adminId,
        reason: reason.trim().isEmpty ? 'Chưa đủ thông tin xác minh' : reason,
      );
    } on AdminNotFoundException catch (error) {
      throw AdminApiException(
        statusCode: 404,
        code: 'REQUEST_NOT_FOUND',
        message: error.message,
      );
    } on AdminConflictException catch (error) {
      throw AdminApiException(
        statusCode: 409,
        code: 'REQUEST_ALREADY_PROCESSED',
        message: error.message,
      );
    }
  }

  Future<Map<String, dynamic>> listUsers() async {
    final List<Map<String, dynamic>> users = await _repository.listUsers();
    return <String, dynamic>{
      'users': users,
      'total': users.length,
    };
  }

  Future<Map<String, dynamic>> updateUserStatus({
    required String adminId,
    required String targetUserId,
    required bool isActive,
  }) async {
    if (adminId == targetUserId && !isActive) {
      throw const AdminApiException(
        statusCode: 400,
        code: 'CANNOT_DISABLE_SELF',
        message: 'Không thể tự khóa tài khoản quản trị đang đăng nhập.',
      );
    }

    try {
      return await _repository.updateUserActiveStatus(
        userId: targetUserId,
        isActive: isActive,
      );
    } on AdminNotFoundException catch (error) {
      throw AdminApiException(
        statusCode: 404,
        code: 'USER_NOT_FOUND',
        message: error.message,
      );
    }
  }

  Future<Map<String, dynamic>> previewPayouts({
    required String? periodStart,
    required String? periodEnd,
  }) async {
    final (String start, String end) = _resolvePeriod(periodStart, periodEnd);
    final List<Map<String, dynamic>> previews =
        await _repository.previewPayouts(periodStart: start, periodEnd: end);
    return <String, dynamic>{
      'periodStart': start,
      'periodEnd': end,
      'items': previews,
      'total': previews.length,
    };
  }

  Future<Map<String, dynamic>> generatePayouts({
    required String? periodStart,
    required String? periodEnd,
  }) async {
    final (String start, String end) = _resolvePeriod(periodStart, periodEnd);
    final List<Map<String, dynamic>> payouts =
        await _repository.generatePayoutsTransaction(
      periodStart: start,
      periodEnd: end,
    );
    return <String, dynamic>{
      'periodStart': start,
      'periodEnd': end,
      'payouts': payouts,
      'total': payouts.length,
    };
  }

  Future<Map<String, dynamic>> listPayouts() async {
    final List<Map<String, dynamic>> payouts = await _repository.listPayouts();
    return <String, dynamic>{
      'payouts': payouts,
      'total': payouts.length,
    };
  }

  Future<Map<String, dynamic>> markPayoutPaid(String payoutId) async {
    try {
      return await _repository.markPayoutPaid(payoutId);
    } on AdminNotFoundException catch (error) {
      throw AdminApiException(
        statusCode: 404,
        code: 'PAYOUT_NOT_FOUND',
        message: error.message,
      );
    }
  }

  Future<Map<String, dynamic>> getStats() => _repository.getPlatformStats();

  (String, String) _resolvePeriod(String? rawStart, String? rawEnd) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime defaultStart =
        today.subtract(Duration(days: today.weekday - 1));
    final DateTime defaultEnd = defaultStart.add(const Duration(days: 6));

    final String start = (rawStart != null && rawStart.trim().isNotEmpty)
        ? rawStart.trim()
        : _fmt(defaultStart);
    final String end = (rawEnd != null && rawEnd.trim().isNotEmpty)
        ? rawEnd.trim()
        : _fmt(defaultEnd);
    return (start, end);
  }

  String _fmt(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
