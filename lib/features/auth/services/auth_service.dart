import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/user_profile_model.dart';

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.user,
  });

  final String accessToken;
  final UserProfileModel user;
}

class AuthService {
  AuthService({required this._apiClient});

  final ApiClient _apiClient;

  String get profileEndpointUrl =>
      '${_apiClient.baseUrl}${ApiConstants.authProfileEndpoint}';

  void setAccessToken(String token) {
    _apiClient.setAuthToken(token);
  }

  void clearAccessToken() {
    _apiClient.clearAuthToken();
  }

  UserProfileModel getGuestProfile() {
    return const UserProfileModel(
      id: 'guest',
      fullName: 'Khách',
      phoneNumber: '',
      email: '',
      membershipBadge: 'Chế độ khách',
      ownerBadge: 'Chủ sân • Đối tác SportBooking',
      avatarUrl: ApiConstants.userAvatarImage,
    );
  }

  Future<AuthSession> login({
    required String identifier,
    required String password,
  }) async {
    final Map<String, dynamic> response = await _apiClient.post(
      ApiConstants.authLoginEndpoint,
      body: <String, dynamic>{
        'identifier': identifier.trim(),
        'password': password,
      },
    );
    return _parseSession(response);
  }

  Future<AuthSession> register({
    required String fullName,
    required String phone,
    String? email,
    required String password,
  }) async {
    final Map<String, dynamic> response = await _apiClient.post(
      ApiConstants.authRegisterEndpoint,
      body: <String, dynamic>{
        'fullName': fullName.trim(),
        'phone': phone.trim(),
        if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
        'password': password,
      },
    );
    return _parseSession(response);
  }

  Future<UserProfileModel> fetchProfile() async {
    final Map<String, dynamic> response = await _apiClient.get(
      ApiConstants.authProfileEndpoint,
    );
    final Object? rawUser = response['user'];
    if (rawUser is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Không thể đọc thông tin tài khoản từ máy chủ.',
      );
    }
    return UserProfileModel.fromJson(rawUser);
  }

  Future<Map<String, dynamic>> submitPartnerRequest(
    Map<String, dynamic> payload,
  ) async {
    return _apiClient.post(
      ApiConstants.partnerRequestsEndpoint,
      body: payload,
    );
  }

  Future<List<Map<String, dynamic>>> fetchMyPartnerRequests() async {
    final Map<String, dynamic> response = await _apiClient.get(
      ApiConstants.partnerMyRequestsEndpoint,
    );
    final Object? raw = response['requests'];
    if (raw is! List<Object?>) {
      return const <Map<String, dynamic>>[];
    }
    return raw.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  AuthSession _parseSession(Map<String, dynamic> response) {
    final Object? token = response['accessToken'];
    final Object? rawUser = response['user'];
    if (token is! String ||
        token.trim().isEmpty ||
        rawUser is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Phản hồi đăng nhập không hợp lệ từ máy chủ.',
      );
    }
    return AuthSession(
      accessToken: token,
      user: UserProfileModel.fromJson(rawUser),
    );
  }
}
