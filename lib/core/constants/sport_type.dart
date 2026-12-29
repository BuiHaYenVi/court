enum SportType {
  all('Tất cả', 'all'),
  badminton('Cầu lông', 'badminton'),
  pickleball('Pickleball', 'pickleball'),
  football('Bóng đá', 'football');

  const SportType(this.label, this.apiValue);

  final String label;
  final String apiValue;

  static SportType fromApiValue(String value) {
    final String normalized = value.trim().toLowerCase();
    for (final SportType type in SportType.values) {
      if (type.apiValue == normalized || type.label.toLowerCase() == normalized) {
        return type;
      }
    }
    return SportType.all;
  }
}
