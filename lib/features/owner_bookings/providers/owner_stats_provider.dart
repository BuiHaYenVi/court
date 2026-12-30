import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../../owner_schedule/models/owner_schedule_model.dart';
import '../models/owner_stats_model.dart';
import '../services/owner_bookings_service.dart';

class OwnerStatsProvider extends ChangeNotifier {
  OwnerStatsProvider({required this._service});

  final OwnerBookingsService _service;

  List<OwnerVenueOption> _venues = <OwnerVenueOption>[];
  String? _selectedVenueId;
  String _range = 'week';
  OwnerDashboardStats? _stats;
  bool _isLoading = false;
  bool _hasInitialized = false;
  String? _errorMessage;
  bool _isDisposed = false;
  int _requestId = 0;

  List<OwnerVenueOption> get venues =>
      List<OwnerVenueOption>.unmodifiable(_venues);
  String? get selectedVenueId => _selectedVenueId;
  String get range => _range;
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
    await loadVenuesAndStats();
  }

  Future<void> loadVenuesAndStats() async {
    final int currentRequestId = ++_requestId;
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final List<OwnerVenueOption> fetched = await _service.fetchVenues();
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _venues = fetched;
      if (_venues.isEmpty) {
        _selectedVenueId = null;
        _stats = null;
        return;
      }
      _selectedVenueId ??= _venues.first.id;
      final OwnerDashboardStats loaded = await _service.fetchDashboardStats(
        venueId: _selectedVenueId!,
        range: _range,
      );
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _stats = loaded;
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
      _errorMessage = 'Không thể tải số liệu thống kê lúc này.';
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isLoading = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<void> selectVenue(String venueId) async {
    if (_selectedVenueId == venueId) {
      return;
    }
    _selectedVenueId = venueId;
    await refresh();
  }

  Future<void> selectRange(String nextRange) async {
    if (_range == nextRange) {
      return;
    }
    _range = nextRange;
    await refresh();
  }

  Future<void> refresh() async {
    final String? venueId = _selectedVenueId;
    if (venueId == null || venueId.isEmpty) {
      await loadVenuesAndStats();
      return;
    }

    final int currentRequestId = ++_requestId;
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final OwnerDashboardStats loaded = await _service.fetchDashboardStats(
        venueId: venueId,
        range: _range,
      );
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _stats = loaded;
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
      _errorMessage = 'Không thể tải số liệu thống kê lúc này.';
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isLoading = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<void> retry() => refresh();

  void resetState({bool notify = true}) {
    _requestId++;
    _venues = <OwnerVenueOption>[];
    _selectedVenueId = null;
    _range = 'week';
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
