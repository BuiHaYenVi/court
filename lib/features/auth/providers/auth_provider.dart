import 'package:flutter/foundation.dart';

import '../../../core/constants/user_role.dart';
import '../../../core/network/api_exception.dart';
import '../models/user_profile_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({required AuthService service})
      : _service = service,
        _userProfile = service.getGuestProfile();

  final AuthService _service;

  UserProfileModel _userProfile;
  UserRole _currentRole = UserRole.player;
  String? _accessToken;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _errorMessage;
  bool _remindBeforeOneHour = true;
  bool _goldenHourOffers = false;
  bool _isDisposed = false;

  UserProfileModel get userProfile => _userProfile;
  UserRole get currentRole => _currentRole;
  String? get accessToken => _accessToken;
  bool get isAuthenticated => _isAuthenticated;
  bool get isGuest => !_isAuthenticated;
  bool get isPlayer => _currentRole == UserRole.player;
  bool get isOwner => _currentRole == UserRole.owner;
  bool get isAdmin => _currentRole == UserRole.admin;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get remindBeforeOneHour => _remindBeforeOneHour;
  bool get goldenHourOffers => _goldenHourOffers;

  void clearError() {
    if (_errorMessage == null) {
      return;
    }
    _errorMessage = null;
    _safeNotifyListeners();
  }

  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final AuthSession session = await _service.login(
        identifier: identifier,
        password: password,
      );
      if (_isDisposed) {
        return false;
      }
      _applySession(session);
      return true;
    } on ApiException catch (error) {
      if (_isDisposed) {
        return false;
      }
      _errorMessage = error.message;
      return false;
    } catch (_) {
      if (_isDisposed) {
        return false;
      }
      _errorMessage = 'Không thể đăng nhập lúc này. Vui lòng thử lại.';
      return false;
    } finally {
      if (!_isDisposed) {
        _isLoading = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<bool> register({
    required String fullName,
    required String phone,
    String? email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final AuthSession session = await _service.register(
        fullName: fullName,
        phone: phone,
        email: email,
        password: password,
      );
      if (_isDisposed) {
        return false;
      }
      _applySession(session);
      return true;
    } on ApiException catch (error) {
      if (_isDisposed) {
        return false;
      }
      _errorMessage = error.message;
      return false;
    } catch (_) {
      if (_isDisposed) {
        return false;
      }
      _errorMessage = 'Không thể đăng ký lúc này. Vui lòng thử lại.';
      return false;
    } finally {
      if (!_isDisposed) {
        _isLoading = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<void> refreshProfile() async {
    if (!_isAuthenticated) {
      return;
    }
    try {
      final UserProfileModel profile = await _service.fetchProfile();
      if (_isDisposed) {
        return;
      }
      _userProfile = profile;
      _currentRole = profile.role;
      _safeNotifyListeners();
    } on ApiException catch (error) {
      if (error.isUnauthorized) {
        _clearSession();
        _safeNotifyListeners();
      }
    } catch (_) {}
  }

  void logout({required VoidCallback onClearRoleState}) {
    onClearRoleState();
    _clearSession();
    _safeNotifyListeners();
  }

  void handleUnauthorized({required VoidCallback onClearRoleState}) {
    if (!_isAuthenticated) {
      return;
    }
    onClearRoleState();
    _clearSession();
    _safeNotifyListeners();
  }

  Future<bool> submitPartnerRequest(Map<String, dynamic> payload) async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();
    try {
      await _service.submitPartnerRequest(payload);
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Không thể gửi hồ sơ đối tác lúc này.';
      return false;
    } finally {
      if (!_isDisposed) {
        _isLoading = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<List<Map<String, dynamic>>> fetchMyPartnerRequests() async {
    if (!_isAuthenticated) {
      return const <Map<String, dynamic>>[];
    }
    try {
      return await _service.fetchMyPartnerRequests();
    } catch (_) {
      return const <Map<String, dynamic>>[];
    }
  }

  void setRemindBeforeOneHour(bool value) {
    if (_remindBeforeOneHour == value) {
      return;
    }
    _remindBeforeOneHour = value;
    _safeNotifyListeners();
  }

  void setGoldenHourOffers(bool value) {
    if (_goldenHourOffers == value) {
      return;
    }
    _goldenHourOffers = value;
    _safeNotifyListeners();
  }

  void _applySession(AuthSession session) {
    _accessToken = session.accessToken;
    _userProfile = session.user;
    _currentRole = session.user.role;
    _isAuthenticated = true;
    _errorMessage = null;
    _service.setAccessToken(session.accessToken);
  }

  void _clearSession() {
    _accessToken = null;
    _userProfile = _service.getGuestProfile();
    _currentRole = UserRole.player;
    _isAuthenticated = false;
    _errorMessage = null;
    _service.clearAccessToken();
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
