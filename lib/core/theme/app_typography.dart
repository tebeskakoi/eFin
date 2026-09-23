import 'package:flutter/material.dart';

class AppTypography {
  // Базовый шрифт
  static const String fontFamily = 'Inter';

  // Заголовки
  static final TextStyle textDdisplayLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 40, height: 48 / 40,
    fontWeight: FontWeight.w900,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle textDisplay = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32, height: 40 / 32,
    fontWeight: FontWeight.w700,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle textH1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28, height: 36 / 28,
    fontWeight: FontWeight.w700,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle textH2 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24, height: 32 / 24,
    fontWeight: FontWeight.w600,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle textH3 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20, height: 28 / 20,
    fontWeight: FontWeight.w600,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle textH4 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18, height: 26 / 18,
    fontWeight: FontWeight.w600,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  // Body
  static final TextStyle textBodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18, height: 26 / 18,
    fontWeight: FontWeight.w400,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle textBodyLargeBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18, height: 26 / 18,
    fontWeight: FontWeight.w700,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle textBody = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16, height: 24 / 16,
    fontWeight: FontWeight.w400,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle textBodyBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16, height: 24 / 16,
    fontWeight: FontWeight.w700,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle textBodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14, height: 20 / 14,
    fontWeight: FontWeight.w400,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle textBodySmallBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14, height: 20 / 14,
    fontWeight: FontWeight.w700,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12, height: 16 / 12,
    fontWeight: FontWeight.w400,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle captionBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12, height: 16 / 12,
    fontWeight: FontWeight.w700,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle overline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11, height: 16 / 11,
    fontWeight: FontWeight.w500,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle micro = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10, height: 14 / 10,
    fontWeight: FontWeight.w500,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  // Цифры
  static final TextStyle numberDisplay = TextStyle(
    fontFamily: fontFamily,
    fontSize: 40, height: 48 / 40,
    fontWeight: FontWeight.w900,
    fontFeatures: [
      FontFeature.tabularFigures(),
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle numberHero = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32, height: 40 / 32,
    fontWeight: FontWeight.w700,
    fontFeatures: [
      FontFeature.tabularFigures(),
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle numberLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24, height: 32 / 24,
    fontWeight: FontWeight.w600,
    fontFeatures: [
      FontFeature.tabularFigures(),
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle numberMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18, height: 26 / 18,
    fontWeight: FontWeight.w600,
    fontFeatures: [
      FontFeature.tabularFigures(),
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle numberSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16, height: 24 / 16,
    fontWeight: FontWeight.w500,
    fontFeatures: [
      FontFeature.tabularFigures(),
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle numberCaption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14, height: 20 / 14,
    fontWeight: FontWeight.w500,
    fontFeatures: [
      FontFeature.tabularFigures(),
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle numberMicro = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12, height: 16 / 12,
    fontWeight: FontWeight.w500,
    fontFeatures: [
      FontFeature.tabularFigures(),
      FontFeature.stylisticSet(1),
    ],
  );

  // Действия
  static final TextStyle buttonLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18, height: 24 / 18,
    fontWeight: FontWeight.w600,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16, height: 20 / 16,
    fontWeight: FontWeight.w600,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle buttonSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14, height: 18 / 14,
    fontWeight: FontWeight.w500,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14, height: 20 / 14,
    fontWeight: FontWeight.w500,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle link = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16, height: 24 / 16,
    fontWeight: FontWeight.w400,
    decoration: TextDecoration.underline,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );

  static final TextStyle linkBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16, height: 24 / 16,
    fontWeight: FontWeight.w700,
    decoration: TextDecoration.underline,
    fontFeatures: [
      FontFeature.stylisticSet(1),
    ],
  );
} 