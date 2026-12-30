import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../../owner_schedule/models/owner_schedule_model.dart';
import '../models/owner_booking_model.dart';
import '../models/qr_checkin_result_model.dart';
import '../services/owner_bookings_service.dart';

class OwnerBookingsProvider extends ChangeNotifier {
  OwnerBookingsProvider({required this._service});

  final OwnerBookingsService _service;

  List<OwnerVenueOption> _venues = <OwnerVenueOption>[];
  String? _selectedVenueId;
  List<OwnerBookingItem> _bookings = <OwnerBookingItem>[];
  OwnerBookingStatus _selectedFilter = OwnerBookingStatus.all;
  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _hasInitialized = false;
  String? _errorMessage;
  String? _actionErrorMessage;
  bool _isDisposed = false;
  int _requestId = 0;

  List<OwnerVenueOption> get venues =>
      List<OwnerVenueOption>.unmodifiable(_venues);
  String? get selectedVenueId => _selectedVenueId;
  List<OwnerBookingItem> get bookings =>
      List<OwnerBookingItem>.unmodifiable(_bookings);
  OwnerBookingStatus get selectedFilter => _selectedFilter;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String? get actionErrorMessage => _actionErrorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty =>
      !_isLoading && _errorMessage == null && _bookings.isEmpty;

  Future<void> initialize() async {
    if (_hasInitialized) {
      return;
    }
    _hasInitialized = true;
    await loadVenuesAndBookings();
  }

  Future<void> loadVenuesAndBookings() async {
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
        _bookings = <OwnerBookingItem>[];
        return;
      }
      _selectedVenueId ??= _venues.first.id;
      final List<OwnerBookingItem> list = await _service.fetchBookings(
        venueId: _selectedVenueId!,
        status: _selectedFilter.apiValue,
      );
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _bookings = list;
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
      _errorMessage = 'Không thể tải danh sách đơn đặt sân.';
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
    await loadBookings();
  }

  Future<void> selectFilter(OwnerBookingStatus filter) async {
    if (_selectedFilter == filter) {
      return;
    }
    _selectedFilter = filter;
    await loadBookings();
  }

  Future<void> loadBookings() async {
    final String? venueId = _selectedVenueId;
    if (venueId == null || venueId.isEmpty) {
      await loadVenuesAndBookings();
      return;
    }

    final int currentRequestId = ++_requestId;
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final List<OwnerBookingItem> list = await _service.fetchBookings(
        venueId: venueId,
        status: _selectedFilter.apiValue,
      );
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _bookings = list;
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
      _errorMessage = 'Không thể tải danh sách đơn đặt sân.';
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isLoading = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<void> retry() => loadBookings();

  Future<QrCheckinResultModel?> checkInBooking(OwnerBookingItem item) async {
    if (_isSubmitting) {
      return null;
    }

    _isSubmitting = true;
    _actionErrorMessage = null;
    _safeNotifyListeners();

    try {
      final QrCheckinResultModel result = await _service.checkIn(
        qrPayload: item.qrPayload.isNotEmpty ? item.qrPayload : null,
        bookingCode: item.bookingCode,
      );
      if (_isDisposed) {
        return null;
      }
      await loadBookings();
      return result;
    } on ApiException catch (error) {
      _actionErrorMessage = error.message;
      return null;
    } catch (_) {
      _actionErrorMessage = 'Không thể check-in đơn lúc này.';
      return null;
    } finally {
      if (!_isDisposed) {
        _isSubmitting = false;
        _safeNotifyListeners();
      }
    }
  }

  void resetState({bool notify = true}) {
    _requestId++;
    _venues = <OwnerVenueOption>[];
    _selectedVenueId = null;
    _bookings = <OwnerBookingItem>[];
    _selectedFilter = OwnerBookingStatus.all;
    _isLoading = false;
    _isSubmitting = false;
    _hasInitialized = false;
    _errorMessage = null;
    _actionErrorMessage = null;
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
