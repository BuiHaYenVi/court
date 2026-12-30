import 'package:postgres/postgres.dart';

import '../config/database.dart';

class UserRecord {
  const UserRecord({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.passwordHash,
    required this.role,
    required this.avatarUrl,
    this.isActive = true,
  });

  final String id;
  final String fullName;
  final String phone;
  final String? email;
  final String passwordHash;
  final String role;
  final String? avatarUrl;
  final bool isActive;

  Map<String, dynamic> toPublicJson() {
    return <String, dynamic>{
      'id': id,
      'fullName': fullName,
      'phoneNumber': phone,
      'email': email ?? '',
      'role': role,
      'isActive': isActive,
      'membershipBadge': 'Người chơi • Thành viên',
      'ownerBadge': 'Chủ sân • Đối tác SportBooking',
      'avatarUrl': avatarUrl ?? 'assets/images/user_avatar.jpg',
      'isOwner': role == 'owner',
      'isAdmin': role == 'admin',
    };
  }

  factory UserRecord.fromRow(ResultRow row) {
    return UserRecord(
      id: row[0].toString(),
      fullName: row[1] as String,
      phone: row[2] as String,
      email: row[3] as String?,
      passwordHash: row[4] as String,
      role: row[5] as String,
      avatarUrl: row[6] as String?,
      isActive: row.length > 7 ? (row[7] as bool? ?? true) : true,
    );
  }
}

class AuthUserStatus {
  const AuthUserStatus({
    required this.id,
    required this.role,
    required this.isActive,
  });

  final String id;
  final String role;
  final bool isActive;
}

class AuthRepository {
  AuthRepository({required Database database}) : _database = database;

  final Database _database;

  Future<UserRecord?> findByIdentifier(String identifier) async {
    final Result result = await _database.pool.execute(
      Sql.named('''
        SELECT id::text, full_name, phone, email, password_hash, role, avatar_url, is_active
        FROM users
        WHERE phone = @identifier OR LOWER(email) = LOWER(@identifier)
        LIMIT 1
      '''),
      parameters: <String, Object?>{
        'identifier': identifier.trim(),
      },
    );

    if (result.isEmpty) {
      return null;
    }
    return UserRecord.fromRow(result.first);
  }

  Future<UserRecord?> findById(String userId) async {
    final Result result = await _database.pool.execute(
      Sql.named('''
        SELECT id::text, full_name, phone, email, password_hash, role, avatar_url, is_active
        FROM users
        WHERE id = @userId::uuid
        LIMIT 1
      '''),
      parameters: <String, Object?>{
        'userId': userId.trim(),
      },
    );

    if (result.isEmpty) {
      return null;
    }
    return UserRecord.fromRow(result.first);
  }

  Future<AuthUserStatus?> findAuthStatusById(String userId) async {
    final Result result = await _database.pool.execute(
      Sql.named('''
        SELECT id::text, role, is_active
        FROM users
        WHERE id = @userId::uuid
        LIMIT 1
      '''),
      parameters: <String, Object?>{
        'userId': userId.trim(),
      },
    );

    if (result.isEmpty) {
      return null;
    }
    final ResultRow row = result.first;
    return AuthUserStatus(
      id: row[0].toString(),
      role: row[1] as String,
      isActive: row[2] as bool? ?? true,
    );
  }

  Future<UserRecord> createUser({
    required String fullName,
    required String phone,
    String? email,
    required String passwordHash,
    String role = 'player',
  }) async {
    final Result result = await _database.pool.execute(
      Sql.named('''
        INSERT INTO users (full_name, phone, email, password_hash, role, avatar_url, is_active)
        VALUES (@fullName, @phone, @email, @passwordHash, @role, 'assets/images/user_avatar.jpg', TRUE)
        RETURNING id::text, full_name, phone, email, password_hash, role, avatar_url, is_active
      '''),
      parameters: <String, Object?>{
        'fullName': fullName.trim(),
        'phone': phone.trim(),
        'email': email == null || email.trim().isEmpty ? null : email.trim(),
        'passwordHash': passwordHash,
        'role': role,
      },
    );

    return UserRecord.fromRow(result.first);
  }
}
