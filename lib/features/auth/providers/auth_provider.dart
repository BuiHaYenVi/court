import 'package:flutter/foundation.dart';

import '../../../core/constants/user_role.dart';
import '../models/user_profile_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({required this._service})
      : _userProfile = _service.getDefaultUserProfile();

  final AuthService _service;

  UserProfileModel _userProfile;
  UserRole _currentRole = UserRole.player;
  bool _remindBeforeOneHour = true;
  bool _goldenHourOffers = false;
  bool _isDisposed = false;

  UserProfileModel get userProfile => _userProfile;
  UserRole get currentRole => _currentRole;
  bool get isPlayer => _currentRole == UserRole.player;
  bool get isOwner => _currentRole == UserRole.owner;
  bool get remindBeforeOneHour => _remindBeforeOneHour;
  bool get goldenHourOffers => _goldenHourOffers;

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

  void switchRole(
    UserRole targetRole, {
    required VoidCallback onClearRoleState,
  }) {
    if (_currentRole == targetRole) {
      return;
    }
    onClearRoleState();
    _currentRole = targetRole;
    _safeNotifyListeners();
  }

  void refreshProfile() {
    _userProfile = _service.getDefaultUserProfile();
    _safeNotifyListeners();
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
