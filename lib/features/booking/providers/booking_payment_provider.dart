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
  });

  final BookingService _service;
  final Duration tickDuration;

  BookingHoldRequest? _lastRequest;
  BookingPaymentModel? _payment;
  int _remainingSeconds = 0;
  PaymentStatus _paymentStatus = PaymentStatus.pending;
  bool _isPolicyExpanded = true;
  bool _isLoading = false;
  bool _isCheckingPayment = false;
  String? _errorMessage;
  Timer? _countdownTimer;
  bool _isDisposed = false;
  int _requestId = 0;

  BookingPaymentModel? get payment => _payment;
  int get remainingSeconds => _remainingSeconds;
  PaymentStatus get paymentStatus => _paymentStatus;
  bool get isPolicyExpanded => _isPolicyExpanded;
  bool get isLoading => _isLoading;
  bool get isCheckingPayment => _isCheckingPayment;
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
    _countdownTimer?.cancel();
    _lastRequest = request;
    _isLoading = true;
    _isCheckingPayment = false;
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
      _remainingSeconds = result.remainingSeconds;
      _paymentStatus = result.paymentStatus;
      _errorMessage = null;
      if (_paymentStatus == PaymentStatus.pending && _remainingSeconds > 0) {
        _startCountdown();
      }
    } on ApiException catch (error) {
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _errorMessage = error.message;
    } catch (_) {
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _errorMessage = 'Đã xảy ra lỗi khi tạo phiên thanh toán. Vui lòng thử lại.';
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isLoading = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<void> retry() => initializePayment(_lastRequest);

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(tickDuration, (Timer timer) {
      if (_isDisposed || _paymentStatus != PaymentStatus.pending) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        _remainingSeconds = 0;
        _paymentStatus = PaymentStatus.expired;
        _payment = _payment?.copyWith(
          remainingSeconds: 0,
          paymentStatus: PaymentStatus.expired,
        );
        timer.cancel();
        _safeNotifyListeners();
        return;
      }
      _remainingSeconds--;
      _payment = _payment?.copyWith(remainingSeconds: _remainingSeconds);
      _safeNotifyListeners();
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
        _isCheckingPayment ||
        _paymentStatus != PaymentStatus.pending) {
      return false;
    }

    final int currentRequestId = _requestId;
    _isCheckingPayment = true;
    _safeNotifyListeners();

    try {
      final PaymentStatus nextStatus =
          await _service.checkPaymentWebhook(current.bookingCode);
      if (_isDisposed || currentRequestId != _requestId) {
        return false;
      }
      _paymentStatus = nextStatus;
      _payment = _payment?.copyWith(paymentStatus: nextStatus);
      if (nextStatus == PaymentStatus.confirmed) {
        _countdownTimer?.cancel();
        return true;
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
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _requestId++;
    _lastRequest = null;
    _payment = null;
    _remainingSeconds = 0;
    _paymentStatus = PaymentStatus.pending;
    _isPolicyExpanded = true;
    _isLoading = false;
    _isCheckingPayment = false;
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
