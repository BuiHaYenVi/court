class ApiConstants {
  const ApiConstants._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080/v1',
  );
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  static const String courtsEndpoint = '/courts';
  static const String courtDetailEndpoint = '/courts/detail';
  static const String courtSlotsEndpoint = '/courts/slots';
  static const String bookingsEndpoint = '/bookings';
  static const String bookingHoldEndpoint = '/bookings/hold';
  static const String myBookingsEndpoint = '/bookings/me';
  static const String paymentWebhookEndpoint = '/payments/vietqr/status';
  static const String ownerScheduleEndpoint = '/owner/schedule';
  static const String ownerBookingsEndpoint = '/owner/bookings';
  static const String ownerStatsEndpoint = '/owner/stats';
  static const String authEndpoint = '/auth';

  static const String badmintonCourtImage = 'assets/images/badminton_arena.jpg';
  static const String pickleballCourtImage = 'assets/images/pickleball_hub.jpg';
  static const String footballCourtImage = 'assets/images/football_star.jpg';
  static const String userAvatarImage = 'assets/images/user_avatar.jpg';
}
