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
    this.role = UserRole.player,
    this.avatarUrl = ApiConstants.userAvatarImage,
  });

  final String id;
  final String fullName;
  final String phoneNumber;
  final String email;
  final String membershipBadge;
  final String ownerBadge;
  final UserRole role;
  final String avatarUrl;

  String get contactSummary {
    if (email.trim().isEmpty) {
      return phoneNumber;
    }
    return '$phoneNumber • $email';
  }

  String badgeForRole(UserRole targetRole) {
    return switch (targetRole) {
      UserRole.owner => ownerBadge,
      UserRole.admin => 'Quản trị viên • SportBooking',
      UserRole.player => membershipBadge,
    };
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

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final String rawRole = (json['role'] as String? ?? 'player').toLowerCase();
    final UserRole parsedRole = switch (rawRole) {
      'owner' => UserRole.owner,
      'admin' => UserRole.admin,
      _ => UserRole.player,
    };

    return UserProfileModel(
      id: json['id'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      email: json['email'] as String? ?? '',
      membershipBadge:
          json['membershipBadge'] as String? ?? 'Người chơi • Thành viên',
      ownerBadge:
          json['ownerBadge'] as String? ?? 'Chủ sân • Đối tác SportBooking',
      role: parsedRole,
      avatarUrl:
          (json['avatarUrl'] as String?)?.trim().isNotEmpty == true
              ? json['avatarUrl'] as String
              : ApiConstants.userAvatarImage,
    );
  }

  UserProfileModel copyWith({
    String? id,
    String? fullName,
    String? phoneNumber,
    String? email,
    String? membershipBadge,
    String? ownerBadge,
    UserRole? role,
    String? avatarUrl,
  }) {
    return UserProfileModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      membershipBadge: membershipBadge ?? this.membershipBadge,
      ownerBadge: ownerBadge ?? this.ownerBadge,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
