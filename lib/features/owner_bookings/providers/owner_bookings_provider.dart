import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/owner_booking_model.dart';
import '../services/owner_bookings_service.dart';

class OwnerBookingsProvider extends ChangeNotifier {
  OwnerBookingsProvider({
    required this._service,
    this.tickDuration = const Duration(seconds: 1),
  });

  final OwnerBookingsService _service;
  final Duration tickDuration;

  List<OwnerBookingItem> _allBookings = <OwnerBookingItem>[];
  OwnerBookingStatus _selectedFilter = OwnerBookingStatus.all;
  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _hasInitialized = false;
  String? _errorMessage;
  bool _isDisposed = false;
  Timer? _countdownTimer;
  int _requestId = 0;

  OwnerBookingStatus get selectedFilter => _selectedFilter;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;

  List<OwnerBookingItem> get filteredBookings {
    if (_selectedFilter == OwnerBookingStatus.all) {
      return List<OwnerBookingItem>.unmodifiable(_allBookings);
    }
    return _allBookings
        .where((OwnerBookingItem item) => item.status == _selectedFilter)
        .toList(growable: false);
  }

  int get filteredCount => filteredBookings.length;

  bool get isEmpty =>
      !_isLoading && _errorMessage == null && filteredBookings.isEmpty;

  Future<void> initialize() async {
    if (_hasInitialized) {
      _syncCountdownTimer();
      return;
    }
    _hasInitialized = true;
    await loadBookings();
  }

  Future<void> loadBookings() async {
    final int currentRequestId = ++_requestId;
    _countdownTimer?.cancel();
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final List<OwnerBookingItem> items = await _service.fetchBookings();
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _allBookings = items;
      _errorMessage = null;
      _syncCountdownTimer();
    } on ApiException catch (error) {
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _errorMessage = error.message;
    } catch (_) {
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _errorMessage = 'Đã xảy ra lỗi khi tải đơn đặt sân. Vui lòng thử lại.';
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isLoading = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<void> retry() => loadBookings();

  void selectFilter(OwnerBookingStatus status) {
    if (_selectedFilter == status) {
      return;
    }
    _selectedFilter = status;
    _safeNotifyListeners();
  }

  Future<bool> confirmBooking(String bookingId) async {
    if (_isSubmitting) {
      return false;
    }
    final int currentRequestId = _requestId;
    _isSubmitting = true;
    _safeNotifyListeners();

    try {
      final OwnerBookingItem updated = await _service.confirmBooking(bookingId);
      if (_isDisposed || currentRequestId != _requestId) {
        return false;
      }
      _replaceBooking(updated);
      _syncCountdownTimer();
      return true;
    } on ApiException {
      return false;
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isSubmitting = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<bool> cancelOrRefundBooking(String bookingId) async {
    if (_isSubmitting) {
      return false;
    }
    final int currentRequestId = _requestId;
    _isSubmitting = true;
    _safeNotifyListeners();

    try {
      final OwnerBookingItem updated =
          await _service.cancelOrRefundBooking(bookingId);
      if (_isDisposed || currentRequestId != _requestId) {
        return false;
      }
      _replaceBooking(updated);
      _syncCountdownTimer();
      return true;
    } on ApiException {
      return false;
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isSubmitting = false;
        _safeNotifyListeners();
      }
    }
  }

  void _replaceBooking(OwnerBookingItem updated) {
    final List<OwnerBookingItem> nextList =
        List<OwnerBookingItem>.from(_allBookings);
    final int index =
        nextList.indexWhere((OwnerBookingItem item) => item.id == updated.id);
    if (index != -1) {
      nextList[index] = updated;
      _allBookings = nextList;
    }
  }

  void _syncCountdownTimer() {
    final bool hasPendingDeposit = _allBookings.any(
      (OwnerBookingItem item) =>
          item.status == OwnerBookingStatus.pendingDeposit &&
          (item.remainingSeconds ?? 0) > 0,
    );
    if (!hasPendingDeposit) {
      _countdownTimer?.cancel();
      _countdownTimer = null;
      return;
    }
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(tickDuration, _handleCountdownTick);
  }

  void _handleCountdownTick(Timer timer) {
    if (_isDisposed) {
      timer.cancel();
      return;
    }

    bool changed = false;
    bool hasRemaining = false;
    final List<OwnerBookingItem> nextList =
        _allBookings.map((OwnerBookingItem item) {
      if (item.status != OwnerBookingStatus.pendingDeposit ||
          item.remainingSeconds == null) {
        return item;
      }
      changed = true;
      final int nextSeconds = item.remainingSeconds! - 1;
      if (nextSeconds <= 0) {
        return item.copyWith(
          status: OwnerBookingStatus.cancelled,
          statusBadgeLabel: 'Hết hạn cọc • Tự động hủy',
          clearRemainingSeconds: true,
        );
      }
      hasRemaining = true;
      return item.copyWith(remainingSeconds: nextSeconds);
    }).toList(growable: false);

    if (!hasRemaining) {
      timer.cancel();
      _countdownTimer = null;
    }

    if (changed) {
      _allBookings = nextList;
      _safeNotifyListeners();
    }
  }

  void stopCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  void resetState({bool notify = true}) {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _requestId++;
    _allBookings = <OwnerBookingItem>[];
    _selectedFilter = OwnerBookingStatus.all;
    _isLoading = false;
    _isSubmitting = false;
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
    _countdownTimer?.cancel();
    _countdownTimer = null;
    super.dispose();
  }
}
