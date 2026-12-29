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
    for (final PaymentStatus status in PaymentStatus.values) {
      if (status.apiValue == normalized) {
        return status;
      }
    }
    return PaymentStatus.pending;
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

class BookingPaymentModel {
  const BookingPaymentModel({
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
    this.remainingSeconds = 578,
    this.paymentStatus = PaymentStatus.pending,
  });

  final String bookingCode;
  final String courtName;
  final SportType sportType;
  final String playDateLabel;
  final String courtAndTimeLabel;
  final int totalPrice;
  final int depositAmount;
  final String bankName;
  final String accountHolder;
  final String accountNumber;
  final String transferContent;
  final int remainingSeconds;
  final PaymentStatus paymentStatus;

  BookingPaymentModel copyWith({
    String? bookingCode,
    String? courtName,
    SportType? sportType,
    String? playDateLabel,
    String? courtAndTimeLabel,
    int? totalPrice,
    int? depositAmount,
    String? bankName,
    String? accountHolder,
    String? accountNumber,
    String? transferContent,
    int? remainingSeconds,
    PaymentStatus? paymentStatus,
  }) {
    return BookingPaymentModel(
      bookingCode: bookingCode ?? this.bookingCode,
      courtName: courtName ?? this.courtName,
      sportType: sportType ?? this.sportType,
      playDateLabel: playDateLabel ?? this.playDateLabel,
      courtAndTimeLabel: courtAndTimeLabel ?? this.courtAndTimeLabel,
      totalPrice: totalPrice ?? this.totalPrice,
      depositAmount: depositAmount ?? this.depositAmount,
      bankName: bankName ?? this.bankName,
      accountHolder: accountHolder ?? this.accountHolder,
      accountNumber: accountNumber ?? this.accountNumber,
      transferContent: transferContent ?? this.transferContent,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      paymentStatus: paymentStatus ?? this.paymentStatus,
    );
  }

  factory BookingPaymentModel.fromJson(Map<String, dynamic> json) {
    return BookingPaymentModel(
      bookingCode: json['bookingCode'] as String? ?? 'ONTO-8492',
      courtName: json['courtName'] as String? ?? '',
      sportType: SportType.fromApiValue(
        json['sportType'] as String? ?? SportType.badminton.apiValue,
      ),
      playDateLabel: json['playDateLabel'] as String? ?? '',
      courtAndTimeLabel: json['courtAndTimeLabel'] as String? ?? '',
      totalPrice: (json['totalPrice'] as num?)?.toInt() ?? 0,
      depositAmount: (json['depositAmount'] as num?)?.toInt() ?? 0,
      bankName: json['bankName'] as String? ?? '',
      accountHolder: json['accountHolder'] as String? ?? '',
      accountNumber: json['accountNumber'] as String? ?? '',
      transferContent: json['transferContent'] as String? ?? '',
      remainingSeconds: (json['remainingSeconds'] as num?)?.toInt() ?? 578,
      paymentStatus: PaymentStatus.fromApiValue(
        json['paymentStatus'] as String? ?? PaymentStatus.pending.apiValue,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'bookingCode': bookingCode,
      'courtName': courtName,
      'sportType': sportType.apiValue,
      'playDateLabel': playDateLabel,
      'courtAndTimeLabel': courtAndTimeLabel,
      'totalPrice': totalPrice,
      'depositAmount': depositAmount,
      'bankName': bankName,
      'accountHolder': accountHolder,
      'accountNumber': accountNumber,
      'transferContent': transferContent,
      'remainingSeconds': remainingSeconds,
      'paymentStatus': paymentStatus.apiValue,
    };
  }
}
