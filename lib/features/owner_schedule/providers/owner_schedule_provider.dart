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

  static final DateTime _defaultDate = DateTime(2026, 12, 28);

  DateTime _selectedDate = _defaultDate;
  OwnerDaySchedule? _daySchedule;
  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _hasInitialized = false;
  String? _errorMessage;
  bool _isDisposed = false;
  Timer? _countdownTimer;
  int _requestId = 0;

  DateTime get selectedDate => _selectedDate;
  OwnerDaySchedule? get daySchedule => _daySchedule;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty =>
      !_isLoading &&
      _errorMessage == null &&
      (_daySchedule == null || _daySchedule!.slots.isEmpty);

  String get venueName => _daySchedule?.venueName ?? 'Phú Thọ Arena';
  String get timeRangeLabel => _daySchedule?.timeRangeLabel ?? '17:00 - 21:00';
  int get totalSessionsToday => _daySchedule?.totalSessionsToday ?? 0;
  int get availableCount => _daySchedule?.availableCount ?? 0;

  List<OwnerScheduleSlot> get slots =>
      List<OwnerScheduleSlot>.unmodifiable(_daySchedule?.slots ?? const <OwnerScheduleSlot>[]);

  List<String> get courtNames {
    final List<String> names = <String>[];
    for (final OwnerScheduleSlot slot in slots) {
      if (!names.contains(slot.courtName)) {
        names.add(slot.courtName);
      }
    }
    return List<String>.unmodifiable(names);
  }

  List<String> get timeLabels {
    final List<String> labels = <String>[];
    for (final OwnerScheduleSlot slot in slots) {
      if (!labels.contains(slot.timeLabel)) {
        labels.add(slot.timeLabel);
      }
    }
    return List<String>.unmodifiable(labels);
  }

  String get formattedSelectedDate {
    final String weekday = switch (_selectedDate.weekday) {
      DateTime.monday => 'Thứ 2',
      DateTime.tuesday => 'Thứ 3',
      DateTime.wednesday => 'Thứ 4',
      DateTime.thursday => 'Thứ 5',
      DateTime.friday => 'Thứ 6',
      DateTime.saturday => 'Thứ 7',
      _ => 'Chủ nhật',
    };
    final String day = _selectedDate.day.toString().padLeft(2, '0');
    final String month = _selectedDate.month.toString().padLeft(2, '0');
    return '$weekday, $day/$month/${_selectedDate.year}';
  }

  Future<void> initialize() async {
    if (_hasInitialized) {
      _syncCountdownTimer();
      return;
    }
    _hasInitialized = true;
    await loadSchedule();
  }

  Future<void> loadSchedule() async {
    final int currentRequestId = ++_requestId;
    _countdownTimer?.cancel();
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final OwnerDaySchedule result =
          await _service.fetchDaySchedule(_selectedDate);
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _daySchedule = result;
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
      _errorMessage = 'Đã xảy ra lỗi khi tải lịch sân. Vui lòng thử lại.';
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isLoading = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<void> retry() => loadSchedule();

  Future<void> goToPreviousDay() async {
    _selectedDate = _selectedDate.subtract(const Duration(days: 1));
    await loadSchedule();
  }

  Future<void> goToNextDay() async {
    _selectedDate = _selectedDate.add(const Duration(days: 1));
    await loadSchedule();
  }

  Future<bool> lockSlot({
    required String courtName,
    required String timeLabel,
    required OwnerLockMode mode,
    required String customerNote,
  }) async {
    if (_isSubmitting) {
      return false;
    }
    final int currentRequestId = _requestId;
    _isSubmitting = true;
    _safeNotifyListeners();

    try {
      final OwnerDaySchedule updated = await _service.lockSlot(
        date: _selectedDate,
        courtName: courtName,
        timeLabel: timeLabel,
        mode: mode,
        customerNote: customerNote,
      );
      if (_isDisposed || currentRequestId != _requestId) {
        return false;
      }
      _daySchedule = updated;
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

  void _syncCountdownTimer() {
    final bool hasHoldingSlots = slots.any(
      (OwnerScheduleSlot slot) =>
          slot.status == OwnerSlotStatus.holding &&
          (slot.remainingSeconds ?? 0) > 0,
    );
    if (!hasHoldingSlots) {
      _countdownTimer?.cancel();
      _countdownTimer = null;
      return;
    }
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(tickDuration, _handleCountdownTick);
  }

  void _handleCountdownTick(Timer timer) {
    final OwnerDaySchedule? current = _daySchedule;
    if (_isDisposed || current == null) {
      timer.cancel();
      return;
    }

    bool changed = false;
    bool hasRemainingHold = false;
    final List<OwnerScheduleSlot> nextSlots =
        current.slots.map((OwnerScheduleSlot slot) {
      if (slot.status != OwnerSlotStatus.holding ||
          slot.remainingSeconds == null) {
        return slot;
      }
      changed = true;
      final int nextSeconds = slot.remainingSeconds! - 1;
      if (nextSeconds <= 0) {
        return slot.copyWith(
          status: OwnerSlotStatus.available,
          titleLabel: 'Trống',
          clearSubtitle: true,
          clearRemainingSeconds: true,
        );
      }
      hasRemainingHold = true;
      return slot.copyWith(remainingSeconds: nextSeconds);
    }).toList(growable: false);

    if (!hasRemainingHold) {
      timer.cancel();
      _countdownTimer = null;
    }

    if (changed) {
      _daySchedule = current.copyWith(slots: nextSlots);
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
    _selectedDate = _defaultDate;
    _daySchedule = null;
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
