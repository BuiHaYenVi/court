import '../../../core/constants/sport_type.dart';

enum SlotStatus {
  available('Trống', 'available'),
  selected('Đang chọn', 'selected'),
  holding('Đang giữ', 'holding'),
  booked('Đã đặt', 'booked'),
  past('Đã qua', 'past');

  const SlotStatus(this.label, this.apiValue);

  final String label;
  final String apiValue;

  bool get isSelectable =>
      this == SlotStatus.available || this == SlotStatus.selected;

  static SlotStatus fromApiValue(String value) {
    final String normalized = value.trim().toLowerCase();
    for (final SlotStatus status in SlotStatus.values) {
      if (status.apiValue == normalized) {
        return status;
      }
    }
    return SlotStatus.available;
  }
}

enum CourtAmenity {
  parking('Bãi giữ xe', 'parking'),
  freeWifi('Wifi miễn phí', 'free_wifi'),
  drinks('Nước uống', 'drinks'),
  racketRental('Thuê vợt', 'racket_rental'),
  ballRental('Thuê bóng', 'ball_rental'),
  shower('Phòng tắm', 'shower');

  const CourtAmenity(this.label, this.apiValue);

  final String label;
  final String apiValue;

  static CourtAmenity fromApiValue(String value) {
    final String normalized = value.trim().toLowerCase();
    for (final CourtAmenity amenity in CourtAmenity.values) {
      if (amenity.apiValue == normalized ||
          amenity.label.toLowerCase() == normalized) {
        return amenity;
      }
    }
    return CourtAmenity.parking;
  }
}

class BookingDateOption {
  const BookingDateOption({
    required this.id,
    required this.weekdayLabel,
    required this.dayLabel,
    required this.monthYearLabel,
    required this.date,
  });

  final String id;
  final String weekdayLabel;
  final String dayLabel;
  final String monthYearLabel;
  final DateTime date;
}

class TimeSlotItem {
  const TimeSlotItem({
    required this.id,
    required this.courtName,
    required this.timeLabel,
    required this.price,
    required this.status,
    this.courtId = '',
    this.startHour = 0,
  });

  final String id;
  final String courtId;
  final String courtName;
  final String timeLabel;
  final int startHour;
  final int price;
  final SlotStatus status;

  int get resolvedStartHour {
    if (startHour > 0) {
      return startHour;
    }
    final List<String> parts = timeLabel.split(':');
    return parts.isEmpty ? 0 : (int.tryParse(parts.first) ?? 0);
  }

  TimeSlotItem copyWith({
    String? id,
    String? courtId,
    String? courtName,
    String? timeLabel,
    int? startHour,
    int? price,
    SlotStatus? status,
  }) {
    return TimeSlotItem(
      id: id ?? this.id,
      courtId: courtId ?? this.courtId,
      courtName: courtName ?? this.courtName,
      timeLabel: timeLabel ?? this.timeLabel,
      startHour: startHour ?? this.startHour,
      price: price ?? this.price,
      status: status ?? this.status,
    );
  }

  factory TimeSlotItem.fromJson(Map<String, dynamic> json) {
    final String courtName = json['courtName'] as String? ?? '';
    final String timeLabel = json['timeLabel'] as String? ?? '';
    final int? parsedHour = (json['startHour'] as num?)?.toInt();
    final int fallbackHour =
        int.tryParse(timeLabel.split(':').first) ?? 0;

    return TimeSlotItem(
      id: json['id'] as String? ?? '${courtName}_$timeLabel',
      courtId: json['courtId'] as String? ?? '',
      courtName: courtName,
      timeLabel: timeLabel,
      startHour: parsedHour ?? fallbackHour,
      price: (json['price'] as num?)?.toInt() ?? 0,
      status: SlotStatus.fromApiValue(json['status'] as String? ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'courtId': courtId,
      'courtName': courtName,
      'timeLabel': timeLabel,
      'startHour': resolvedStartHour,
      'price': price,
      'status': status.apiValue,
    };
  }
}

class CourtDetailModel {
  const CourtDetailModel({
    required this.id,
    required this.name,
    required this.address,
    required this.rating,
    required this.imageUrl,
    required this.amenities,
    required this.isFavorite,
    required this.pricePerHour,
    this.sportType = SportType.badminton,
  });

  final String id;
  final String name;
  final String address;
  final double rating;
  final String imageUrl;
  final List<CourtAmenity> amenities;
  final bool isFavorite;
  final int pricePerHour;
  final SportType sportType;

  CourtDetailModel copyWith({
    String? id,
    String? name,
    String? address,
    double? rating,
    String? imageUrl,
    List<CourtAmenity>? amenities,
    bool? isFavorite,
    int? pricePerHour,
    SportType? sportType,
  }) {
    return CourtDetailModel(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      rating: rating ?? this.rating,
      imageUrl: imageUrl ?? this.imageUrl,
      amenities: amenities ?? this.amenities,
      isFavorite: isFavorite ?? this.isFavorite,
      pricePerHour: pricePerHour ?? this.pricePerHour,
      sportType: sportType ?? this.sportType,
    );
  }

  factory CourtDetailModel.fromJson(Map<String, dynamic> json) {
    final List<Object?> rawAmenities =
        json['amenities'] as List<Object?>? ?? const <Object?>[];
    return CourtDetailModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      imageUrl: json['imageUrl'] as String? ?? '',
      amenities: rawAmenities
          .whereType<String>()
          .map(CourtAmenity.fromApiValue)
          .toList(growable: false),
      isFavorite: json['isFavorite'] as bool? ?? false,
      pricePerHour: (json['pricePerHour'] as num?)?.toInt() ?? 0,
      sportType: SportType.fromApiValue(
        json['sportType'] as String? ?? SportType.badminton.apiValue,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'address': address,
      'rating': rating,
      'imageUrl': imageUrl,
      'amenities': amenities.map((CourtAmenity a) => a.apiValue).toList(),
      'isFavorite': isFavorite,
      'pricePerHour': pricePerHour,
      'sportType': sportType.apiValue,
    };
  }
}
