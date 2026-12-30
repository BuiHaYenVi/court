import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/owner_schedule_model.dart';
import '../services/owner_schedule_service.dart';

class OwnerScheduleProvider extends ChangeNotifier {
  OwnerScheduleProvider({
    required this._service,
    this.tickDuration = const Duration(seconds: 1),
  });

  final OwnerScheduleService _service;
  final Duration tickDuration;

  List<OwnerVenueOption> _venues = <OwnerVenueOption>[];
  String? _selectedVenueId;
  DateTime _selectedDate = _today();
  OwnerDaySchedule? _schedule;
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _actionErrorMessage;
  bool _hasInitialized = false;
  Timer? _countdownTimer;
  bool _isDisposed = false;
  int _requestId = 0;

  static DateTime _today() {
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  List<OwnerVenueOption> get venues =>
      List<OwnerVenueOption>.unmodifiable(_venues);
  String? get selectedVenueId => _selectedVenueId;
  DateTime get selectedDate => _selectedDate;
  OwnerDaySchedule? get schedule => _schedule;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String? get actionErrorMessage => _actionErrorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty =>
      !_isLoading &&
      _errorMessage == null &&
      (_schedule == null || _schedule!.slots.isEmpty);

  List<String> get courtNames {
    final List<OwnerScheduleSlot> slots =
        _schedule?.slots ?? const <OwnerScheduleSlot>[];
    final List<String> names = <String>[];
    for (final OwnerScheduleSlot slot in slots) {
      if (!names.contains(slot.courtName)) {
        names.add(slot.courtName);
      }
    }
    return List<String>.unmodifiable(names);
  }

  List<String> get timeLabels {
    final List<OwnerScheduleSlot> slots =
        _schedule?.slots ?? const <OwnerScheduleSlot>[];
    final List<String> labels = <String>[];
    for (final OwnerScheduleSlot slot in slots) {
      if (!labels.contains(slot.timeLabel)) {
        labels.add(slot.timeLabel);
      }
    }
    return List<String>.unmodifiable(labels);
  }

  Future<void> initialize() async {
    if (_hasInitialized) {
      return;
    }
    _hasInitialized = true;
    await loadVenuesAndSchedule();
  }

  Future<void> loadVenuesAndSchedule() async {
    final int currentRequestId = ++_requestId;
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final List<OwnerVenueOption> fetchedVenues = await _service.fetchVenues();
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _venues = fetchedVenues;
      if (_venues.isEmpty) {
        _selectedVenueId = null;
        _schedule = null;
        _errorMessage = null;
        return;
      }
      _selectedVenueId ??= _venues.first.id;
      final OwnerDaySchedule loaded = await _service.fetchDaySchedule(
        venueId: _selectedVenueId!,
        date: _selectedDate,
      );
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _schedule = loaded;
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
      _errorMessage = 'Không thể tải lịch sân lúc này. Vui lòng thử lại.';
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
    await loadSchedule();
  }

  Future<void> goToPreviousDay() async {
    _selectedDate = _selectedDate.subtract(const Duration(days: 1));
    await loadSchedule();
  }

  Future<void> goToNextDay() async {
    _selectedDate = _selectedDate.add(const Duration(days: 1));
    await loadSchedule();
  }

  Future<void> loadSchedule() async {
    final String? venueId = _selectedVenueId;
    if (venueId == null || venueId.isEmpty) {
      await loadVenuesAndSchedule();
      return;
    }

    final int currentRequestId = ++_requestId;
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final OwnerDaySchedule loaded = await _service.fetchDaySchedule(
        venueId: venueId,
        date: _selectedDate,
      );
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _schedule = loaded;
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
      _errorMessage = 'Không thể tải lịch sân lúc này. Vui lòng thử lại.';
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isLoading = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<void> retry() => loadSchedule();

  Future<bool> blockSlot({
    required OwnerScheduleSlot slot,
    required String reason,
  }) async {
    final String? venueId = _selectedVenueId;
    if (venueId == null || _isSubmitting) {
      return false;
    }

    _isSubmitting = true;
    _actionErrorMessage = null;
    _safeNotifyListeners();

    try {
      await _service.blockSlot(
        venueId: venueId,
        courtId: slot.courtId,
        date: _selectedDate,
        startHour: slot.startHour,
        reason: reason,
      );
      if (_isDisposed) {
        return false;
      }
      await loadSchedule();
      return true;
    } on ApiException catch (error) {
      _actionErrorMessage = error.message;
      return false;
    } catch (_) {
      _actionErrorMessage = 'Không thể khóa khung giờ lúc này.';
      return false;
    } finally {
      if (!_isDisposed) {
        _isSubmitting = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<bool> unblockSlot(String blockId) async {
    if (_isSubmitting) {
      return false;
    }

    _isSubmitting = true;
    _actionErrorMessage = null;
    _safeNotifyListeners();

    try {
      await _service.unblockSlot(blockId);
      if (_isDisposed) {
        return false;
      }
      await loadSchedule();
      return true;
    } on ApiException catch (error) {
      _actionErrorMessage = error.message;
      return false;
    } catch (_) {
      _actionErrorMessage = 'Không thể mở khóa khung giờ lúc này.';
      return false;
    } finally {
      if (!_isDisposed) {
        _isSubmitting = false;
        _safeNotifyListeners();
      }
    }
  }

  void _syncCountdownTimer() {
    final bool hasHolding = _schedule?.slots.any(
          (OwnerScheduleSlot slot) =>
              slot.status == OwnerSlotStatus.holding &&
              (slot.remainingSeconds ?? 0) > 0,
        ) ??
        false;

    if (!hasHolding) {
      _countdownTimer?.cancel();
      _countdownTimer = null;
      return;
    }

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(tickDuration, (_) {
      if (_isDisposed || _schedule == null) {
        _countdownTimer?.cancel();
        return;
      }
      bool changed = false;
      final List<OwnerScheduleSlot> updated = _schedule!.slots.map((slot) {
        if (slot.status == OwnerSlotStatus.holding &&
            (slot.remainingSeconds ?? 0) > 0) {
          changed = true;
          return slot.copyWith(remainingSeconds: slot.remainingSeconds! - 1);
        }
        return slot;
      }).toList(growable: false);
      if (changed) {
        _schedule = _schedule!.copyWith(slots: updated);
        _safeNotifyListeners();
      } else {
        _countdownTimer?.cancel();
        _countdownTimer = null;
      }
    });
  }

  void resetState({bool notify = true}) {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _requestId++;
    _venues = <OwnerVenueOption>[];
    _selectedVenueId = null;
    _selectedDate = _today();
    _schedule = null;
    _isLoading = false;
    _isSubmitting = false;
    _errorMessage = null;
    _actionErrorMessage = null;
    _hasInitialized = false;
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
