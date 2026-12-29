import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../core/network/api_exception.dart';
import '../models/booking_payment_model.dart';
import '../services/booking_service.dart';

class BookingPaymentProvider extends ChangeNotifier {
  BookingPaymentProvider({
    required this._service,
    this.tickDuration = const Duration(seconds: 1),
    this.pollDuration = const Duration(seconds: 3),
  });

  final BookingService _service;
  final Duration tickDuration;
  final Duration pollDuration;

  BookingHoldRequest? _lastRequest;
  BookingPaymentModel? _payment;
  int _remainingSeconds = 0;
  PaymentStatus _paymentStatus = PaymentStatus.pending;
  bool _isPolicyExpanded = true;
  bool _isLoading = false;
  bool _isCheckingPayment = false;
  bool _isConflictError = false;
  String? _errorMessage;
  Timer? _countdownTimer;
  Timer? _pollingTimer;
  bool _isDisposed = false;
  int _requestId = 0;

  BookingPaymentModel? get payment => _payment;
  int get remainingSeconds => _remainingSeconds;
  PaymentStatus get paymentStatus => _paymentStatus;
  bool get isPolicyExpanded => _isPolicyExpanded;
  bool get isLoading => _isLoading;
  bool get isCheckingPayment => _isCheckingPayment;
  bool get isConflictError => _isConflictError;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty => !_isLoading && _errorMessage == null && _payment == null;

  String get formattedCountdown {
    final int safeSeconds = _remainingSeconds < 0 ? 0 : _remainingSeconds;
    final int minutes = safeSeconds ~/ 60;
    final int seconds = safeSeconds % 60;
    final String mm = minutes.toString().padLeft(2, '0');
    final String ss = seconds.toString().padLeft(2, '0');
    return '$mm : $ss';
  }

  Future<void> initializePayment(BookingHoldRequest? request) async {
    final int currentRequestId = ++_requestId;
    _cancelTimers();
    _lastRequest = request;
    _isLoading = true;
    _isCheckingPayment = false;
    _isConflictError = false;
    _errorMessage = null;
    _payment = null;
    _isPolicyExpanded = true;
    _safeNotifyListeners();

    try {
      final BookingPaymentModel result =
          await _service.createBookingHold(request);
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _payment = result;
      _paymentStatus = result.paymentStatus;
      _remainingSeconds = _computeRemainingSeconds(
        expiresAt: result.expiresAt,
        fallbackSeconds: result.remainingSeconds,
      );
      _errorMessage = null;
      _isConflictError = false;
      if (_paymentStatus == PaymentStatus.pending && _remainingSeconds > 0) {
        _startCountdown();
        _startPolling();
      } else if (_paymentStatus == PaymentStatus.pending &&
          _remainingSeconds <= 0) {
        _paymentStatus = PaymentStatus.expired;
        _payment = _payment?.copyWith(
          remainingSeconds: 0,
          paymentStatus: PaymentStatus.expired,
          bookingStatus: 'expired',
        );
      }
    } on ApiException catch (error) {
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _isConflictError = error.isConflict;
      _errorMessage = error.message;
    } catch (_) {
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _isConflictError = false;
      _errorMessage =
          'Đã xảy ra lỗi khi tạo phiên thanh toán. Vui lòng thử lại.';
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isLoading = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<void> retry() => initializePayment(_lastRequest);

  int _computeRemainingSeconds({
    required DateTime? expiresAt,
    required int fallbackSeconds,
  }) {
    if (expiresAt != null) {
      final int diff = expiresAt.difference(DateTime.now().toUtc()).inSeconds;
      return diff > 0 ? diff : 0;
    }
    return fallbackSeconds > 0 ? fallbackSeconds : 0;
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(tickDuration, (Timer timer) {
      if (_isDisposed || _paymentStatus != PaymentStatus.pending) {
        timer.cancel();
        return;
      }
      final BookingPaymentModel? current = _payment;
      final int nextRemaining = current?.expiresAt != null
          ? current!.expiresAt!.difference(DateTime.now().toUtc()).inSeconds
          : _remainingSeconds - 1;

      if (nextRemaining <= 0) {
        _remainingSeconds = 0;
        _paymentStatus = PaymentStatus.expired;
        _payment = _payment?.copyWith(
          remainingSeconds: 0,
          paymentStatus: PaymentStatus.expired,
          bookingStatus: 'expired',
        );
        _cancelTimers();
        _safeNotifyListeners();
        return;
      }
      _remainingSeconds = nextRemaining;
      _payment = _payment?.copyWith(remainingSeconds: _remainingSeconds);
      _safeNotifyListeners();
    });
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    if (_payment == null || _payment!.bookingId.isEmpty) {
      return;
    }
    _pollingTimer = Timer.periodic(pollDuration, (_) {
      if (_isDisposed || _paymentStatus != PaymentStatus.pending) {
        _pollingTimer?.cancel();
        return;
      }
      if (!_isCheckingPayment) {
        confirmPaymentWebhook();
      }
    });
  }

  void togglePolicyExpanded() {
    _isPolicyExpanded = !_isPolicyExpanded;
    _safeNotifyListeners();
  }

  Future<void> copyToClipboard(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
  }

  Future<bool> confirmPaymentWebhook() async {
    final BookingPaymentModel? current = _payment;
    if (current == null ||
        current.bookingId.isEmpty ||
        _isCheckingPayment ||
        _paymentStatus != PaymentStatus.pending) {
      return false;
    }

    final int currentRequestId = _requestId;
    _isCheckingPayment = true;
    _safeNotifyListeners();

    try {
      final BookingPaymentStatusResponse statusRes =
          await _service.checkPaymentStatus(current.bookingId);
      if (_isDisposed || currentRequestId != _requestId) {
        return false;
      }
      _paymentStatus = statusRes.paymentStatus;
      _remainingSeconds = _computeRemainingSeconds(
        expiresAt: statusRes.expiresAt ?? current.expiresAt,
        fallbackSeconds: statusRes.remainingSeconds,
      );
      _payment = _payment?.copyWith(
        paymentStatus: statusRes.paymentStatus,
        bookingStatus: statusRes.status,
        expiresAt: statusRes.expiresAt ?? current.expiresAt,
        remainingSeconds: _remainingSeconds,
        qrToken: statusRes.qrToken ?? current.qrToken,
      );
      if (statusRes.paymentStatus == PaymentStatus.confirmed) {
        _cancelTimers();
        return true;
      }
      if (statusRes.paymentStatus == PaymentStatus.expired) {
        _cancelTimers();
        return false;
      }
      return false;
    } on ApiException {
      return false;
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isCheckingPayment = false;
        _safeNotifyListeners();
      }
    }
  }

  void resetState({bool notify = true}) {
    _cancelTimers();
    _requestId++;
    _lastRequest = null;
    _payment = null;
    _remainingSeconds = 0;
    _paymentStatus = PaymentStatus.pending;
    _isPolicyExpanded = true;
    _isLoading = false;
    _isCheckingPayment = false;
    _isConflictError = false;
    _errorMessage = null;
    if (notify) {
      _safeNotifyListeners();
    }
  }

  void _cancelTimers() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _cancelTimers();
    super.dispose();
  }
}
