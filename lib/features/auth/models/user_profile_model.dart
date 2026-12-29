import '../../../core/constants/api_constants.dart';
import '../../../core/constants/user_role.dart';

class UserProfileModel {
  const UserProfileModel({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.membershipBadge,
    required this.ownerBadge,
    this.avatarUrl = ApiConstants.userAvatarImage,
  });

  final String id;
  final String fullName;
  final String phoneNumber;
  final String email;
  final String membershipBadge;
  final String ownerBadge;
  final String avatarUrl;

  String get contactSummary => '$phoneNumber • $email';

  String badgeForRole(UserRole role) {
    return role == UserRole.owner ? ownerBadge : membershipBadge;
  }

  String get initials {
    final List<String> parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return 'U';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  UserProfileModel copyWith({
    String? id,
    String? fullName,
    String? phoneNumber,
    String? email,
    String? membershipBadge,
    String? ownerBadge,
    String? avatarUrl,
  }) {
    return UserProfileModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      membershipBadge: membershipBadge ?? this.membershipBadge,
      ownerBadge: ownerBadge ?? this.ownerBadge,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
