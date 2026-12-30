class ApiConstants {
  const ApiConstants._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080/v1',
  );
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  static const String authEndpoint = '/auth';
  static const String authLoginEndpoint = '/auth/login';
  static const String authRegisterEndpoint = '/auth/register';
  static const String authProfileEndpoint = '/auth/profile';

  static const String venuesEndpoint = '/venues';
  static const String courtsEndpoint = '/venues';
  static String venueDetailEndpoint(String venueId) => '/venues/$venueId';
  static String venueAvailabilityEndpoint(String venueId) =>
      '/venues/$venueId/availability';
  static String venueFavoriteEndpoint(String venueId) =>
      '/venues/$venueId/favorite';

  static const String bookingsEndpoint = '/bookings';
  static const String bookingHoldEndpoint = '/bookings/hold';
  static const String myBookingsEndpoint = '/bookings/me';
  static String bookingCancelEndpoint(String bookingId) =>
      '/bookings/$bookingId/cancel';
  static String bookingRescheduleEndpoint(String bookingId) =>
      '/bookings/$bookingId/reschedule';
  static const String paymentsEndpoint = '/payments';
  static const String paymentWebhookEndpoint = '/payments/vietqr-webhook';
  static String bookingPaymentStatusEndpoint(String bookingId) =>
      '/bookings/$bookingId/payment-status';

  static const String ownerVenuesEndpoint = '/owner/venues';
  static const String ownerScheduleEndpoint = '/owner/schedule';
  static const String ownerBlockSlotEndpoint = '/owner/slots/block';
  static String ownerUnblockSlotEndpoint(String blockId) =>
      '/owner/slots/block/$blockId';
  static const String ownerBookingsEndpoint = '/owner/bookings';
  static const String ownerCheckInEndpoint = '/owner/check-in';
  static const String ownerStatsEndpoint = '/owner/stats';

  static const String badmintonCourtImage = 'assets/images/badminton_arena.jpg';
  static const String pickleballCourtImage = 'assets/images/pickleball_hub.jpg';
  static const String footballCourtImage = 'assets/images/football_star.jpg';
  static const String userAvatarImage = 'assets/images/user_avatar.jpg';
}
