import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/qr_checkin_result_model.dart';
import '../services/owner_bookings_service.dart';

class OwnerQrProvider extends ChangeNotifier {
  OwnerQrProvider({required this._service});

  final OwnerBookingsService _service;

  bool _isSubmitting = false;
  QrCheckinResultModel? _lastResult;
  String? _errorMessage;
  bool _isDisposed = false;

  bool get isSubmitting => _isSubmitting;
  QrCheckinResultModel? get lastResult => _lastResult;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;

  Future<bool> submitCheckIn(String rawInput) async {
    final String clean = rawInput.trim();
    if (clean.isEmpty) {
      _errorMessage = 'Vui lòng nhập mã QR (SBCHECKIN-...) hoặc mã đơn (#SB...).';
      _lastResult = null;
      _safeNotifyListeners();
      return false;
    }

    _isSubmitting = true;
    _errorMessage = null;
    _lastResult = null;
    _safeNotifyListeners();

    final bool isQrToken = clean.toUpperCase().startsWith('SBCHECKIN-');

    try {
      final QrCheckinResultModel result = await _service.checkIn(
        qrPayload: isQrToken ? clean : null,
        bookingCode: isQrToken ? null : clean,
      );
      if (_isDisposed) {
        return false;
      }
      _lastResult = result;
      _errorMessage = null;
      return true;
    } on ApiException catch (error) {
      if (_isDisposed) {
        return false;
      }
      _errorMessage = error.message;
      _lastResult = null;
      return false;
    } catch (_) {
      if (_isDisposed) {
        return false;
      }
      _errorMessage = 'Không thể thực hiện check-in lúc này.';
      _lastResult = null;
      return false;
    } finally {
      if (!_isDisposed) {
        _isSubmitting = false;
        _safeNotifyListeners();
      }
    }
  }

  void clearResult() {
    _lastResult = null;
    _errorMessage = null;
    _safeNotifyListeners();
  }

  void resetState({bool notify = true}) {
    _isSubmitting = false;
    _lastResult = null;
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
