import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/owner_stats_model.dart';
import '../services/owner_bookings_service.dart';

class OwnerStatsProvider extends ChangeNotifier {
  OwnerStatsProvider({required this._service});

  final OwnerBookingsService _service;

  OwnerDashboardStats? _stats;
  bool _isLoading = false;
  bool _hasInitialized = false;
  String? _errorMessage;
  bool _isDisposed = false;
  int _requestId = 0;

  OwnerDashboardStats? get stats => _stats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty => !_isLoading && _errorMessage == null && _stats == null;

  Future<void> initialize() async {
    if (_hasInitialized) {
      return;
    }
    _hasInitialized = true;
    await loadStats();
  }

  Future<void> loadStats() async {
    final int currentRequestId = ++_requestId;
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final OwnerDashboardStats result = await _service.fetchDashboardStats();
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _stats = result;
      _errorMessage = null;
    } on ApiException catch (error) {
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _errorMessage = error.message;
    } catch (_) {
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _errorMessage = 'Đã xảy ra lỗi khi tải thống kê. Vui lòng thử lại.';
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isLoading = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<void> refresh() => loadStats();

  Future<void> retry() => loadStats();

  void resetState({bool notify = true}) {
    _requestId++;
    _stats = null;
    _isLoading = false;
    _hasInitialized = false;
    _errorMessage = null;
    if (notify) {
      _safeNotifyListeners();
    }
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
