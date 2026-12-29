enum CourtStatus {
  available('Trống', 'available'),
  held('Đang giữ', 'held'),
  booked('Đã đặt', 'booked');

  const CourtStatus(this.label, this.apiValue);

  final String label;
  final String apiValue;

  static CourtStatus fromApiValue(String value) {
    final String normalized = value.trim().toLowerCase();
    for (final CourtStatus status in CourtStatus.values) {
      if (status.apiValue == normalized) {
        return status;
      }
    }
    return CourtStatus.available;
  }
}
