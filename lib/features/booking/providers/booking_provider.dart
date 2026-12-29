import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/court_detail_model.dart';
import '../services/booking_service.dart';

class BookingProvider extends ChangeNotifier {
  BookingProvider({required this._service});

  final BookingService _service;

  String? _activeCourtId;
  CourtDetailModel? _courtDetail;
  List<BookingDateOption> _dates = <BookingDateOption>[];
  BookingDateOption? _selectedDate;
  List<TimeSlotItem> _timeSlots = <TimeSlotItem>[];
  bool _isLoading = false;
  bool _isLoadingSlots = false;
  String? _errorMessage;
  String? _slotsErrorMessage;
  bool _isDisposed = false;
  int _requestId = 0;

  CourtDetailModel? get courtDetail => _courtDetail;
  List<BookingDateOption> get dates =>
      List<BookingDateOption>.unmodifiable(_dates);
  BookingDateOption? get selectedDate => _selectedDate;
  List<TimeSlotItem> get timeSlots =>
      List<TimeSlotItem>.unmodifiable(_timeSlots);
  bool get isLoading => _isLoading;
  bool get isLoadingSlots => _isLoadingSlots;
  String? get errorMessage => _errorMessage;
  String? get slotsErrorMessage => _slotsErrorMessage;
  bool get hasError => _errorMessage != null;
  bool get hasSlotsError => _slotsErrorMessage != null;
  bool get isEmpty => !_isLoading && _errorMessage == null && _courtDetail == null;
  bool get isSlotsEmpty =>
      !_isLoading &&
      !_isLoadingSlots &&
      _slotsErrorMessage == null &&
      _timeSlots.isEmpty;

  List<TimeSlotItem> get selectedSlots => _timeSlots
      .where((TimeSlotItem slot) => slot.status == SlotStatus.selected)
      .toList(growable: false);

  int get selectedCount => selectedSlots.length;

  int get totalPrice => selectedSlots.fold<int>(
        0,
        (int sum, TimeSlotItem slot) => sum + slot.price,
      );

  bool get canContinue => selectedCount > 0 && !_isLoading && !_isLoadingSlots;

  List<String> get courtNames {
    final List<String> names = <String>[];
    for (final TimeSlotItem slot in _timeSlots) {
      if (!names.contains(slot.courtName)) {
        names.add(slot.courtName);
      }
    }
    return List<String>.unmodifiable(names);
  }

  List<String> get timeLabels {
    final List<String> labels = <String>[];
    for (final TimeSlotItem slot in _timeSlots) {
      if (!labels.contains(slot.timeLabel)) {
        labels.add(slot.timeLabel);
      }
    }
    return List<String>.unmodifiable(labels);
  }

  Future<void> loadCourtDetail(String courtId) async {
    final int currentRequestId = ++_requestId;
    _activeCourtId = courtId;
    _dates = _service.getAvailableDates();
    _selectedDate = _dates.isNotEmpty ? _dates.first : null;
    _isLoading = true;
    _isLoadingSlots = false;
    _errorMessage = null;
    _slotsErrorMessage = null;
    _timeSlots = <TimeSlotItem>[];
    _safeNotifyListeners();

    try {
      final CourtDetailModel detail = await _service.fetchCourtDetail(courtId);
      final List<TimeSlotItem> slots = _selectedDate == null
          ? const <TimeSlotItem>[]
          : await _service.fetchTimeSlots(
              courtId: courtId,
              dateId: _selectedDate!.id,
            );
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _courtDetail = detail;
      _timeSlots = slots;
      _errorMessage = null;
      _slotsErrorMessage = null;
    } on ApiException catch (error) {
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _errorMessage = error.message;
    } catch (_) {
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _errorMessage = 'Đã xảy ra lỗi khi tải chi tiết sân. Vui lòng thử lại.';
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isLoading = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<void> retry() async {
    final String? courtId = _activeCourtId;
    if (courtId == null) {
      return;
    }
    await loadCourtDetail(courtId);
  }

  Future<void> selectDate(BookingDateOption dateOption) async {
    if (_selectedDate?.id == dateOption.id || _activeCourtId == null) {
      return;
    }
    _selectedDate = dateOption;
    await _loadSlotsForSelectedDate();
  }

  Future<void> retrySlots() async {
    if (_activeCourtId == null || _selectedDate == null) {
      return;
    }
    await _loadSlotsForSelectedDate();
  }

  Future<void> _loadSlotsForSelectedDate() async {
    final String? courtId = _activeCourtId;
    final BookingDateOption? dateOption = _selectedDate;
    if (courtId == null || dateOption == null) {
      return;
    }

    final int currentRequestId = ++_requestId;
    _isLoadingSlots = true;
    _slotsErrorMessage = null;
    _safeNotifyListeners();

    try {
      final List<TimeSlotItem> slots = await _service.fetchTimeSlots(
        courtId: courtId,
        dateId: dateOption.id,
      );
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _timeSlots = slots;
      _slotsErrorMessage = null;
    } on ApiException catch (error) {
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _slotsErrorMessage = error.message;
    } catch (_) {
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _slotsErrorMessage = 'Không thể tải danh sách khung giờ. Vui lòng thử lại.';
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isLoadingSlots = false;
        _safeNotifyListeners();
      }
    }
  }

  void toggleSlotSelection(String slotId) {
    final int index =
        _timeSlots.indexWhere((TimeSlotItem slot) => slot.id == slotId);
    if (index == -1) {
      return;
    }

    final TimeSlotItem target = _timeSlots[index];
    if (!target.status.isSelectable) {
      return;
    }

    final SlotStatus nextStatus = target.status == SlotStatus.selected
        ? SlotStatus.available
        : SlotStatus.selected;
    final List<TimeSlotItem> updated = List<TimeSlotItem>.from(_timeSlots);
    updated[index] = target.copyWith(status: nextStatus);
    _timeSlots = updated;
    _safeNotifyListeners();
  }

  Future<void> toggleFavorite() async {
    final CourtDetailModel? current = _courtDetail;
    if (current == null) {
      return;
    }

    _courtDetail = current.copyWith(isFavorite: !current.isFavorite);
    _safeNotifyListeners();

    try {
      final CourtDetailModel synced = await _service.toggleFavorite(current.id);
      if (_isDisposed || _courtDetail?.id != current.id) {
        return;
      }
      _courtDetail = synced;
      _safeNotifyListeners();
    } catch (_) {
      if (_isDisposed || _courtDetail?.id != current.id) {
        return;
      }
      _courtDetail = current;
      _safeNotifyListeners();
    }
  }

  void resetState() {
    _requestId++;
    _activeCourtId = null;
    _courtDetail = null;
    _dates = <BookingDateOption>[];
    _selectedDate = null;
    _timeSlots = <TimeSlotItem>[];
    _isLoading = false;
    _isLoadingSlots = false;
    _errorMessage = null;
    _slotsErrorMessage = null;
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
