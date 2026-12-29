import '../constants/app_constants.dart';

class CurrencyFormatter {
  const CurrencyFormatter._();

  static String formatVnd(int amount) {
    final String raw = amount.abs().toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      final int reverseIndex = raw.length - i;
      buffer.write(raw[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    final String prefix = amount < 0 ? '-' : '';
    return '$prefix${buffer.toString()}đ';
  }

  static String formatVndPerHour(int pricePerHour) {
    final String formatted = formatVnd(pricePerHour);
    return '${formatted.substring(0, formatted.length - 1)}${AppConstants.currencyUnitPerHour}';
  }

  static String formatVndPerHourSpaced(int pricePerHour) {
    return '${formatVnd(pricePerHour)} / giờ';
  }

  static String formatCompactThousands(int amount) {
    final int thousands = (amount / 1000).round();
    return '${thousands}k';
  }

  static String formatDistanceKm(double distanceKm) {
    return '${distanceKm.toStringAsFixed(1)} km';
  }
}
