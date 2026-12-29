import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/qr_checkin_result_model.dart';
import '../services/owner_bookings_service.dart';

class OwnerQrProvider extends ChangeNotifier {
  OwnerQrProvider({required this._service});

  final OwnerBookingsService _service;

  static const String demoQrPayload = 'ONTO-CHECKIN-8492-PHUTHO';
  static const Duration _duplicateCooldown = Duration(seconds: 2);

  bool _isTorchOn = false;
  bool _isScanning = true;
  bool _isLookingUp = false;
  bool _isSubmitting = false;
  QrCheckinResultModel? _scannedResult;
  String? _errorMessage;
  String? _lastScannedCode;
  DateTime? _lastScanTimestamp;
  bool _hasInitialized = false;
  bool _isDisposed = false;
  int _requestId = 0;

  bool get isTorchOn => _isTorchOn;
  bool get isScanning => _isScanning;
  bool get isLookingUp => _isLookingUp;
  bool get isSubmitting => _isSubmitting;
  QrCheckinResultModel? get scannedResult => _scannedResult;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;

  Future<void> initialize({bool autoLoadDemo = true}) async {
    if (_hasInitialized) {
      return;
    }
    _hasInitialized = true;
    if (autoLoadDemo) {
      await onQrDetected(demoQrPayload);
    }
  }

  void toggleTorch() {
    _isTorchOn = !_isTorchOn;
    _safeNotifyListeners();
  }

  Future<void> onQrDetected(String code) async {
    final String normalized = code.trim();
    if (normalized.isEmpty || _isLookingUp || _isSubmitting) {
      return;
    }

    final DateTime now = DateTime.now();
    final bool isRecentDuplicate = _lastScannedCode == normalized &&
        _lastScanTimestamp != null &&
        now.difference(_lastScanTimestamp!) < _duplicateCooldown;
    if (isRecentDuplicate && _scannedResult != null && _errorMessage == null) {
      return;
    }

    final int currentRequestId = ++_requestId;
    _lastScannedCode = normalized;
    _lastScanTimestamp = now;
    _isScanning = false;
    _isLookingUp = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final QrCheckinResultModel result =
          await _service.lookupBookingByQr(normalized);
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _scannedResult = result;
      _errorMessage = null;
    } on ApiException catch (error) {
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _scannedResult = null;
      _errorMessage = error.message;
    } catch (_) {
      if (_isDisposed || currentRequestId != _requestId) {
        return;
      }
      _scannedResult = null;
      _errorMessage = 'Đã xảy ra lỗi khi đọc mã QR. Vui lòng thử lại.';
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isLookingUp = false;
        _safeNotifyListeners();
      }
    }
  }

  Future<void> retryLastScan() async {
    final String code = _lastScannedCode ?? demoQrPayload;
    _lastScanTimestamp = null;
    await onQrDetected(code);
  }

  Future<bool> confirmCheckIn() async {
    final QrCheckinResultModel? current = _scannedResult;
    if (current == null || current.isCheckedIn || _isSubmitting) {
      return false;
    }

    final int currentRequestId = _requestId;
    _isSubmitting = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final QrCheckinResultModel updated =
          await _service.confirmCheckIn(current.bookingId);
      if (_isDisposed || currentRequestId != _requestId) {
        return false;
      }
      _scannedResult = updated;
      return true;
    } on ApiException catch (error) {
      if (_isDisposed || currentRequestId != _requestId) {
        return false;
      }
      _errorMessage = error.message;
      return false;
    } finally {
      if (!_isDisposed && currentRequestId == _requestId) {
        _isSubmitting = false;
        _safeNotifyListeners();
      }
    }
  }

  void resetScanner() {
    _requestId++;
    _isScanning = true;
    _isLookingUp = false;
    _isSubmitting = false;
    _scannedResult = null;
    _errorMessage = null;
    _lastScannedCode = null;
    _lastScanTimestamp = null;
    _safeNotifyListeners();
  }

  void resetState({bool notify = true}) {
    _requestId++;
    _isTorchOn = false;
    _isScanning = true;
    _isLookingUp = false;
    _isSubmitting = false;
    _scannedResult = null;
    _errorMessage = null;
    _lastScannedCode = null;
    _lastScanTimestamp = null;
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
    super.dispose();
  }
}
