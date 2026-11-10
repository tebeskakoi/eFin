import 'package:flutter/material.dart';

class AppRadii {
  static const double xsm = 4;
  static const double sm = 8;
  static const double smd = 12;
  static const double md = 16;
  static const double lg = 32;
  static const double full = 9999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius smdAll = BorderRadius.all(Radius.circular(smd));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius fullAll = BorderRadius.all(Radius.circular(full));

  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius topLgAll = BorderRadius.vertical(
    top: Radius.circular(lg),
  );
  static const BorderRadius bottomLgAll = BorderRadius.vertical(
    bottom: Radius.circular(lg),
  );
}
