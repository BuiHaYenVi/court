import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

class AdminService {
  AdminService({required this._apiClient});

  final ApiClient _apiClient;

  Future<List<Map<String, dynamic>>> fetchPartnerRequests({
    String status = 'all',
  }) async {
    final Map<String, dynamic> response = await _apiClient.get(
      ApiConstants.adminPartnerRequestsEndpoint,
      queryParameters: <String, String>{'status': status},
    );
    final Object? raw = response['requests'];
    if (raw is! List<Object?>) {
      return const <Map<String, dynamic>>[];
    }
    return raw.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<void> approvePartnerRequest(String id) async {
    await _apiClient.post(ApiConstants.adminApprovePartnerEndpoint(id));
  }

  Future<void> rejectPartnerRequest(String id, {String reason = ''}) async {
    await _apiClient.post(
      ApiConstants.adminRejectPartnerEndpoint(id),
      body: <String, dynamic>{'reason': reason},
    );
  }

  Future<List<Map<String, dynamic>>> fetchUsers() async {
    final Map<String, dynamic> response =
        await _apiClient.get(ApiConstants.adminUsersEndpoint);
    final Object? raw = response['users'];
    if (raw is! List<Object?>) {
      return const <Map<String, dynamic>>[];
    }
    return raw.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<void> updateUserStatus(String userId, {required bool isActive}) async {
    await _apiClient.patch(
      ApiConstants.adminUserStatusEndpoint(userId),
      body: <String, dynamic>{'isActive': isActive},
    );
  }

  Future<List<Map<String, dynamic>>> previewPayouts({
    String? periodStart,
    String? periodEnd,
  }) async {
    final Map<String, dynamic> response = await _apiClient.get(
      ApiConstants.adminPayoutsPreviewEndpoint,
      queryParameters: <String, String>{
        'periodStart': ?periodStart,
        'periodEnd': ?periodEnd,
      },
    );
    final Object? raw = response['items'];
    if (raw is! List<Object?>) {
      return const <Map<String, dynamic>>[];
    }
    return raw.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<List<Map<String, dynamic>>> generatePayouts() async {
    final Map<String, dynamic> response = await _apiClient.post(
      ApiConstants.adminPayoutsGenerateEndpoint,
      body: const <String, dynamic>{},
    );
    final Object? raw = response['payouts'];
    if (raw is! List<Object?>) {
      return const <Map<String, dynamic>>[];
    }
    return raw.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<List<Map<String, dynamic>>> fetchPayouts() async {
    final Map<String, dynamic> response =
        await _apiClient.get(ApiConstants.adminPayoutsEndpoint);
    final Object? raw = response['payouts'];
    if (raw is! List<Object?>) {
      return const <Map<String, dynamic>>[];
    }
    return raw.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<void> markPayoutPaid(String id) async {
    await _apiClient.post(ApiConstants.adminMarkPayoutPaidEndpoint(id));
  }

  Future<Map<String, dynamic>> fetchStats() async {
    return _apiClient.get(ApiConstants.adminStatsEndpoint);
  }
}
