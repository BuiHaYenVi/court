class AppConstants {
  const AppConstants._();

  static const String appName = 'SportBooking';
  static const String defaultArea = 'TP. Hồ Chí Minh';
  static const List<String> supportedAreas = <String>[
    'TP. Hồ Chí Minh',
    'Hà Nội',
    'Đà Nẵng',
    'Bình Dương',
    'Đồng Nai',
  ];

  static const String currencyUnitPerHour = 'đ/giờ';
  static const Duration mockApiDelay = Duration(milliseconds: 350);
  static const Duration searchDebounce = Duration(milliseconds: 250);
}
