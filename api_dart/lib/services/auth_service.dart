import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:postgres/postgres.dart';

import '../repositories/auth_repository.dart';
import '../utils/password_hasher.dart';

class AuthException implements Exception {
  const AuthException({
    required this.statusCode,
    required this.code,
    required this.message,
  });

  final int statusCode;
  final String code;
  final String message;
}

class AuthService {
  AuthService({
    required AuthRepository repository,
    required PasswordHasher passwordHasher,
    required String jwtSecret,
    Duration tokenLifetime = const Duration(days: 7),
  })  : _repository = repository,
        _passwordHasher = passwordHasher,
        _jwtSecret = jwtSecret,
        _tokenLifetime = tokenLifetime;

  final AuthRepository _repository;
  final PasswordHasher _passwordHasher;
  final String _jwtSecret;
  final Duration _tokenLifetime;

  Future<Map<String, dynamic>> register({
    required String fullName,
    required String phone,
    String? email,
    required String password,
  }) async {
    final String cleanName = fullName.trim();
    final String cleanPhone = phone.trim();
    final String? cleanEmail =
        email == null || email.trim().isEmpty ? null : email.trim();

    if (cleanName.isEmpty) {
      throw const AuthException(
        statusCode: 400,
        code: 'INVALID_FULL_NAME',
        message: 'Vui lòng nhập họ và tên.',
      );
    }
    if (cleanPhone.length < 9) {
      throw const AuthException(
        statusCode: 400,
        code: 'INVALID_PHONE',
        message: 'Số điện thoại không hợp lệ.',
      );
    }
    if (password.length < 6) {
      throw const AuthException(
        statusCode: 400,
        code: 'WEAK_PASSWORD',
        message: 'Mật khẩu phải có ít nhất 6 ký tự.',
      );
    }

    final String passwordHash = _passwordHasher.hash(password);
    try {
      final UserRecord user = await _repository.createUser(
        fullName: cleanName,
        phone: cleanPhone,
        email: cleanEmail,
        passwordHash: passwordHash,
        role: 'player',
      );
      final String accessToken = _issueToken(user);
      return <String, dynamic>{
        'accessToken': accessToken,
        'user': user.toPublicJson(),
      };
    } on ServerException catch (error) {
      if (error.code == '23505') {
        throw const AuthException(
          statusCode: 409,
          code: 'ACCOUNT_EXISTS',
          message: 'Số điện thoại hoặc email đã được đăng ký.',
        );
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    final String cleanIdentifier = identifier.trim();
    if (cleanIdentifier.isEmpty || password.isEmpty) {
      throw const AuthException(
        statusCode: 400,
        code: 'MISSING_CREDENTIALS',
        message: 'Vui lòng nhập số điện thoại/email và mật khẩu.',
      );
    }

    final UserRecord? user = await _repository.findByIdentifier(cleanIdentifier);
    if (user == null || !_passwordHasher.verify(password, user.passwordHash)) {
      throw const AuthException(
        statusCode: 401,
        code: 'INVALID_CREDENTIALS',
        message: 'Sai thông tin đăng nhập hoặc mật khẩu.',
      );
    }
    if (!user.isActive) {
      throw const AuthException(
        statusCode: 403,
        code: 'ACCOUNT_DISABLED',
        message: 'Tài khoản của bạn đã bị khóa. Vui lòng liên hệ quản trị viên.',
      );
    }

    final String accessToken = _issueToken(user);
    return <String, dynamic>{
      'accessToken': accessToken,
      'user': user.toPublicJson(),
    };
  }

  Future<Map<String, dynamic>> getProfile(String userId) async {
    final UserRecord? user = await _repository.findById(userId);
    if (user == null) {
      throw const AuthException(
        statusCode: 404,
        code: 'USER_NOT_FOUND',
        message: 'Không tìm thấy tài khoản người dùng.',
      );
    }
    return <String, dynamic>{
      'user': user.toPublicJson(),
    };
  }

  String _issueToken(UserRecord user) {
    final JWT jwt = JWT(<String, dynamic>{
      'sub': user.id,
      'role': user.role,
      'phone': user.phone,
    });
    return jwt.sign(
      SecretKey(_jwtSecret),
      expiresIn: _tokenLifetime,
    );
  }
}
