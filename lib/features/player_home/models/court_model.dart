import '../../../core/constants/sport_type.dart';
import '../../../core/utils/currency_formatter.dart';

class CourtModel {
  const CourtModel({
    required this.id,
    required this.name,
    required this.sportType,
    required this.district,
    required this.distanceKm,
    required this.courtSummary,
    required this.rating,
    required this.pricePerHour,
    required this.imageUrl,
    this.isFavorite = false,
  });

  final String id;
  final String name;
  final SportType sportType;
  final String district;
  final double distanceKm;
  final String courtSummary;
  final double rating;
  final int pricePerHour;
  final String imageUrl;
  final bool isFavorite;

  String get formattedSubtitle {
    final String formattedDistance = CurrencyFormatter.formatDistanceKm(distanceKm);
    return '$district • Cách $formattedDistance • $courtSummary';
  }

  CourtModel copyWith({
    String? id,
    String? name,
    SportType? sportType,
    String? district,
    double? distanceKm,
    String? courtSummary,
    double? rating,
    int? pricePerHour,
    String? imageUrl,
    bool? isFavorite,
  }) {
    return CourtModel(
      id: id ?? this.id,
      name: name ?? this.name,
      sportType: sportType ?? this.sportType,
      district: district ?? this.district,
      distanceKm: distanceKm ?? this.distanceKm,
      courtSummary: courtSummary ?? this.courtSummary,
      rating: rating ?? this.rating,
      pricePerHour: pricePerHour ?? this.pricePerHour,
      imageUrl: imageUrl ?? this.imageUrl,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  factory CourtModel.fromJson(Map<String, dynamic> json) {
    return CourtModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      sportType: SportType.fromApiValue(json['sportType'] as String? ?? ''),
      district: json['district'] as String? ?? '',
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0,
      courtSummary: json['courtSummary'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      pricePerHour: (json['pricePerHour'] as num?)?.toInt() ?? 0,
      imageUrl: json['imageUrl'] as String? ?? '',
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'sportType': sportType.apiValue,
      'district': district,
      'distanceKm': distanceKm,
      'courtSummary': courtSummary,
      'rating': rating,
      'pricePerHour': pricePerHour,
      'imageUrl': imageUrl,
      'isFavorite': isFavorite,
    };
  }
}
