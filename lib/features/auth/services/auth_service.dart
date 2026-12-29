import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../models/user_profile_model.dart';

class AuthService {
  AuthService({required this._apiClient});

  final ApiClient _apiClient;

  String get profileEndpointUrl =>
      '${_apiClient.baseUrl}${ApiConstants.authEndpoint}/profile';

  UserProfileModel getDefaultUserProfile() {
    return const UserProfileModel(
      id: 'user_minh_tuan',
      fullName: 'Nguyễn Minh Tuấn',
      phoneNumber: '0903 842 190',
      email: 'minhtuan@onto.vn',
      membershipBadge: 'Người chơi • Hạng Bạc',
      ownerBadge: 'Chủ sân • Đối tác ONTO',
      avatarUrl: ApiConstants.userAvatarImage,
    );
  }
}
