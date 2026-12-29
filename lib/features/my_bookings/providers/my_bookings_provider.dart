import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/my_booking_model.dart';
import '../services/my_bookings_service.dart';

class MyBookingsProvider extends ChangeNotifier {
  MyBookingsProvider({required this._service});

  final MyBookingsService _service;

  List<MyBookingItem> _allBookings = <MyBookingItem>[];
  BookingTabStatus _selectedTab = BookingTabStatus.upcoming;
  bool _isLoading = false;
  bool _isMutating = false;
  bool _hasInitialized = false;
  String? _errorMessage;
  bool _isDisposed = false;
  int _requestId = 0;

  BookingTabStatus get selectedTab => _selectedTab;
  bool get isLoading => _isLoading;
  bool get isMutating => _isMutating;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;

  List<MyBookingItem> get filteredBookings => _allBookings
      .where((MyBookingItem item) => item.tabStatus == _selectedTab)
      .toList(growable: false);

  int get upcomingCount => _allBookings
      .where((MyBookingItem item) => item.tabStatus == BookingTabStatus.upcoming)
      .length;

  bool get isEmpty =>
      !_isLoading && _errorMessage == null && filteredBookings.isEmpty;

  Future<void> initialize() async {
    if (_hasInitialized) {
      return;
    }
    _hasInitialized = true;
    await loadBookings();
  }

  Future<void> loadBookings() async {
    final int currentRequestId = ++_requestId;
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final List<MyBookingItem> items = await _service.fetchBookings();
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _allBookings = items;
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
      _errorMessage = 'Đã xảy ra lỗi khi tải lịch đặt sân. Vui lòng thử lại.';
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isLoading = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<void> retry() => loadBookings();

  void selectTab(BookingTabStatus tab) {
    if (_selectedTab == tab) {
      return;
    }
    _selectedTab = tab;
    _safeNotifyListeners();
  }

  Future<bool> cancelBooking(String bookingId) async {
    if (_isMutating) {
      return false;
    }
    final int currentRequestId = _requestId;
    _isMutating = true;
    _safeNotifyListeners();

    try {
      final MyBookingItem updated = await _service.cancelBooking(bookingId);
      if (_isDisposed || currentRequestId != _requestId) {
        return false;
      }
      final List<MyBookingItem> nextList = List<MyBookingItem>.from(_allBookings);
      final int index =
          nextList.indexWhere((MyBookingItem item) => item.id == bookingId);
      if (index != -1) {
        nextList[index] = updated;
        _allBookings = nextList;
      }
      return true;
    } on ApiException {
      return false;
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isMutating = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<bool> rescheduleBooking(
    String bookingId, {
    required String newTimeLabel,
  }) async {
    if (_isMutating) {
      return false;
    }
    final int currentRequestId = _requestId;
    _isMutating = true;
    _safeNotifyListeners();

    try {
      final MyBookingItem updated = await _service.rescheduleBooking(
        bookingId,
        newTimeLabel: newTimeLabel,
      );
      if (_isDisposed || currentRequestId != _requestId) {
        return false;
      }
      final List<MyBookingItem> nextList = List<MyBookingItem>.from(_allBookings);
      final int index =
          nextList.indexWhere((MyBookingItem item) => item.id == bookingId);
      if (index != -1) {
        nextList[index] = updated;
        _allBookings = nextList;
      }
      return true;
    } on ApiException {
      return false;
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isMutating = false;
        _safeNotifyListeners();
      }
    }
  }

  void resetState() {
    _requestId++;
    _allBookings = <MyBookingItem>[];
    _selectedTab = BookingTabStatus.upcoming;
    _isLoading = false;
    _isMutating = false;
    _hasInitialized = false;
    _errorMessage = null;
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
