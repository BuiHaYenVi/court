import 'package:material_ui/material_ui.dart';

class AppRadius {
  const AppRadius._();

  static const double card = 20;
  static const double container = 18;
  static const double input = 16;
  static const double button = 20;
  static const double chip = 20;
  static const double slot = 12;
  static const double dateTile = 16;
  static const double badge = 12;
  static const double pill = 999;

  static const BorderRadius cardBorder = BorderRadius.all(Radius.circular(card));
  static const BorderRadius containerBorder = BorderRadius.all(Radius.circular(container));
  static const BorderRadius inputBorder = BorderRadius.all(Radius.circular(input));
  static const BorderRadius buttonBorder = BorderRadius.all(Radius.circular(button));
  static const BorderRadius chipBorder = BorderRadius.all(Radius.circular(chip));
  static const BorderRadius slotBorder = BorderRadius.all(Radius.circular(slot));
  static const BorderRadius dateTileBorder = BorderRadius.all(Radius.circular(dateTile));
  static const BorderRadius badgeBorder = BorderRadius.all(Radius.circular(badge));
  static const BorderRadius pillBorder = BorderRadius.all(Radius.circular(pill));
  static const BorderRadius cardTopBorder = BorderRadius.vertical(
    top: Radius.circular(card),
  );
  static const BorderRadius sheetTopBorder = BorderRadius.vertical(
    top: Radius.circular(card),
  );
}
