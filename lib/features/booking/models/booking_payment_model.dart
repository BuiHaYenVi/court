import '../../../core/constants/sport_type.dart';
import 'court_detail_model.dart';

enum PaymentStatus {
  pending('Đang chờ thanh toán', 'pending'),
  confirmed('Đã xác nhận thanh toán', 'confirmed'),
  expired('Hết thời gian giữ chỗ', 'expired');

  const PaymentStatus(this.label, this.apiValue);

  final String label;
  final String apiValue;

  static PaymentStatus fromApiValue(String value) {
    final String normalized = value.trim().toLowerCase();
    switch (normalized) {
      case 'confirmed':
      case 'checked_in':
      case 'completed':
        return PaymentStatus.confirmed;
      case 'expired':
      case 'cancelled':
        return PaymentStatus.expired;
      default:
        return PaymentStatus.pending;
    }
  }
}

class BookingHoldRequest {
  const BookingHoldRequest({
    required this.courtDetail,
    required this.selectedDate,
    required this.selectedSlots,
  });

  final CourtDetailModel courtDetail;
  final BookingDateOption selectedDate;
  final List<TimeSlotItem> selectedSlots;
}

class BookingPaymentStatusResponse {
  const BookingPaymentStatusResponse({
    required this.bookingId,
    required this.bookingCode,
    required this.status,
    required this.paymentStatus,
    this.expiresAt,
    this.remainingSeconds = 0,
    this.qrToken,
  });

  final String bookingId;
  final String bookingCode;
  final String status;
  final PaymentStatus paymentStatus;
  final DateTime? expiresAt;
  final int remainingSeconds;
  final String? qrToken;

  factory BookingPaymentStatusResponse.fromJson(Map<String, dynamic> json) {
    final String rawStatus = json['status'] as String? ?? 'holding';
    final String? rawExpiresAt = json['expiresAt'] as String?;
    return BookingPaymentStatusResponse(
      bookingId: json['bookingId'] as String? ?? '',
      bookingCode: json['bookingCode'] as String? ?? '',
      status: rawStatus,
      paymentStatus: PaymentStatus.fromApiValue(rawStatus),
      expiresAt:
          rawExpiresAt == null ? null : DateTime.tryParse(rawExpiresAt)?.toUtc(),
      remainingSeconds: (json['remainingSeconds'] as num?)?.toInt() ?? 0,
      qrToken: json['qrToken'] as String?,
    );
  }
}

class BookingPaymentModel {
  const BookingPaymentModel({
    required this.bookingId,
    required this.bookingCode,
    required this.courtName,
    required this.sportType,
    required this.playDateLabel,
    required this.courtAndTimeLabel,
    required this.totalPrice,
    required this.depositAmount,
    required this.bankName,
    required this.accountHolder,
    required this.accountNumber,
    required this.transferContent,
    this.bankBin = '',
    this.vietQrUrl = '',
    this.expiresAt,
    this.remainingSeconds = 0,
    this.paymentStatus = PaymentStatus.pending,
    this.bookingStatus = 'holding',
    this.qrToken,
  });

  final String bookingId;
  final String bookingCode;
  final String courtName;
  final SportType sportType;
  final String playDateLabel;
  final String courtAndTimeLabel;
  final int totalPrice;
  final int depositAmount;
  final String bankBin;
  final String bankName;
  final String accountHolder;
  final String accountNumber;
  final String transferContent;
  final String vietQrUrl;
  final DateTime? expiresAt;
  final int remainingSeconds;
  final PaymentStatus paymentStatus;
  final String bookingStatus;
  final String? qrToken;

  BookingPaymentModel copyWith({
    String? bookingId,
    String? bookingCode,
    String? courtName,
    SportType? sportType,
    String? playDateLabel,
    String? courtAndTimeLabel,
    int? totalPrice,
    int? depositAmount,
    String? bankBin,
    String? bankName,
    String? accountHolder,
    String? accountNumber,
    String? transferContent,
    String? vietQrUrl,
    DateTime? expiresAt,
    int? remainingSeconds,
    PaymentStatus? paymentStatus,
    String? bookingStatus,
    String? qrToken,
  }) {
    return BookingPaymentModel(
      bookingId: bookingId ?? this.bookingId,
      bookingCode: bookingCode ?? this.bookingCode,
      courtName: courtName ?? this.courtName,
      sportType: sportType ?? this.sportType,
      playDateLabel: playDateLabel ?? this.playDateLabel,
      courtAndTimeLabel: courtAndTimeLabel ?? this.courtAndTimeLabel,
      totalPrice: totalPrice ?? this.totalPrice,
      depositAmount: depositAmount ?? this.depositAmount,
      bankBin: bankBin ?? this.bankBin,
      bankName: bankName ?? this.bankName,
      accountHolder: accountHolder ?? this.accountHolder,
      accountNumber: accountNumber ?? this.accountNumber,
      transferContent: transferContent ?? this.transferContent,
      vietQrUrl: vietQrUrl ?? this.vietQrUrl,
      expiresAt: expiresAt ?? this.expiresAt,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      bookingStatus: bookingStatus ?? this.bookingStatus,
      qrToken: qrToken ?? this.qrToken,
    );
  }

  factory BookingPaymentModel.fromJson(Map<String, dynamic> json) {
    final String? rawExpiresAt = json['expiresAt'] as String?;
    return BookingPaymentModel(
      bookingId: json['bookingId'] as String? ?? '',
      bookingCode: json['bookingCode'] as String? ?? '',
      courtName: json['courtName'] as String? ?? '',
      sportType: SportType.fromApiValue(
        json['sportType'] as String? ?? SportType.badminton.apiValue,
      ),
      playDateLabel: json['playDateLabel'] as String? ?? '',
      courtAndTimeLabel: json['courtAndTimeLabel'] as String? ?? '',
      totalPrice: (json['totalPrice'] as num?)?.toInt() ?? 0,
      depositAmount: (json['depositAmount'] as num?)?.toInt() ?? 0,
      bankBin: json['bankBin'] as String? ?? '',
      bankName: json['bankName'] as String? ?? '',
      accountHolder: json['accountHolder'] as String? ?? '',
      accountNumber: json['accountNumber'] as String? ?? '',
      transferContent: json['transferContent'] as String? ?? '',
      vietQrUrl: json['vietQrUrl'] as String? ?? '',
      expiresAt:
          rawExpiresAt == null ? null : DateTime.tryParse(rawExpiresAt)?.toUtc(),
      remainingSeconds: (json['remainingSeconds'] as num?)?.toInt() ?? 0,
      paymentStatus: PaymentStatus.fromApiValue(
        json['paymentStatus'] as String? ?? PaymentStatus.pending.apiValue,
      ),
      bookingStatus: json['bookingStatus'] as String? ?? 'holding',
      qrToken: json['qrToken'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'bookingId': bookingId,
      'bookingCode': bookingCode,
      'courtName': courtName,
      'sportType': sportType.apiValue,
      'playDateLabel': playDateLabel,
      'courtAndTimeLabel': courtAndTimeLabel,
      'totalPrice': totalPrice,
      'depositAmount': depositAmount,
      'bankBin': bankBin,
      'bankName': bankName,
      'accountHolder': accountHolder,
      'accountNumber': accountNumber,
      'transferContent': transferContent,
      'vietQrUrl': vietQrUrl,
      'expiresAt': expiresAt?.toIso8601String(),
      'remainingSeconds': remainingSeconds,
      'paymentStatus': paymentStatus.apiValue,
      'bookingStatus': bookingStatus,
      if (qrToken != null) 'qrToken': qrToken,
    };
  }
}
