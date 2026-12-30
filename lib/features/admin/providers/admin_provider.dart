import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../services/admin_service.dart';

class AdminProvider extends ChangeNotifier {
  AdminProvider({required this._service});

  final AdminService _service;

  List<Map<String, dynamic>> _requests = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _users = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _payoutPreviews = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _payouts = <Map<String, dynamic>>[];
  Map<String, dynamic> _stats = const <String, dynamic>{};
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  bool _isDisposed = false;

  List<Map<String, dynamic>> get requests => _requests;
  List<Map<String, dynamic>> get users => _users;
  List<Map<String, dynamic>> get payoutPreviews => _payoutPreviews;
  List<Map<String, dynamic>> get payouts => _payouts;
  Map<String, dynamic> get stats => _stats;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Future<void> loadPartnerRequests() async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotify();
    try {
      _requests = await _service.fetchPartnerRequests();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Không thể tải danh sách hồ sơ đối tác.';
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> approveRequest(String id) async {
    _isSubmitting = true;
    _safeNotify();
    try {
      await _service.approvePartnerRequest(id);
      await loadPartnerRequests();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  Future<bool> rejectRequest(String id, {String reason = ''}) async {
    _isSubmitting = true;
    _safeNotify();
    try {
      await _service.rejectPartnerRequest(id, reason: reason);
      await loadPartnerRequests();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  Future<void> loadUsers() async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotify();
    try {
      _users = await _service.fetchUsers();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Không thể tải danh sách tài khoản.';
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> toggleUserActive(String userId, {required bool isActive}) async {
    _isSubmitting = true;
    _safeNotify();
    try {
      await _service.updateUserStatus(userId, isActive: isActive);
      await loadUsers();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  Future<void> loadPayoutsAndStats() async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotify();
    try {
      _stats = await _service.fetchStats();
      _payoutPreviews = await _service.previewPayouts();
      _payouts = await _service.fetchPayouts();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Không thể tải dữ liệu đối soát & thống kê.';
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> generatePayouts() async {
    _isSubmitting = true;
    _safeNotify();
    try {
      await _service.generatePayouts();
      await loadPayoutsAndStats();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  Future<bool> markPayoutPaid(String id) async {
    _isSubmitting = true;
    _safeNotify();
    try {
      await _service.markPayoutPaid(id);
      await loadPayoutsAndStats();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  void resetState() {
    _requests = <Map<String, dynamic>>[];
    _users = <Map<String, dynamic>>[];
    _payoutPreviews = <Map<String, dynamic>>[];
    _payouts = <Map<String, dynamic>>[];
    _stats = const <String, dynamic>{};
    _isLoading = false;
    _isSubmitting = false;
    _errorMessage = null;
    _safeNotify();
  }

  void _safeNotify() {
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
