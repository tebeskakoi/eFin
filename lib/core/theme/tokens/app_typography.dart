import 'package:flutter/material.dart';

class AppTypography {
  static const String fontFamily = 'Inter';

  static const _textFeatures = [FontFeature.enable('ss01')];
  static const _numberFeatures = [
    FontFeature.enable('ss01'),
    FontFeature.tabularFigures(),
  ];

  // ── Текст ────────────────────────────────────────────────

  static const TextStyle textH1 = TextStyle(
    fontSize: 28,
    height: 32 / 28,
    fontWeight: FontWeight.w700,
    fontFeatures: _textFeatures,
  );

  static const TextStyle textH2 = TextStyle(
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w600,
    fontFeatures: _textFeatures,
  );

  static const TextStyle textH3 = TextStyle(
    fontSize: 20,
    height: 28 / 20,
    fontWeight: FontWeight.w600,
    fontFeatures: _textFeatures,
  );

  static const TextStyle textH4 = TextStyle(
    fontSize: 18,
    height: 26 / 18,
    fontWeight: FontWeight.w600,
    fontFeatures: _textFeatures,
  );

  static const TextStyle textBodyLarge = TextStyle(
    fontSize: 18,
    height: 26 / 18,
    fontWeight: FontWeight.w400,
    fontFeatures: _textFeatures,
  );

  static const TextStyle textBodyLargeBold = TextStyle(
    fontSize: 18,
    height: 26 / 18,
    fontWeight: FontWeight.w700,
    fontFeatures: _textFeatures,
  );

  static const TextStyle textBody = TextStyle(
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    fontFeatures: _textFeatures,
  );

  static const TextStyle textBodyBold = TextStyle(
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w700,
    fontFeatures: _textFeatures,
  );

  static const TextStyle textBodySmall = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    fontFeatures: _textFeatures,
  );

  static const TextStyle textBodySmallBold = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w700,
    fontFeatures: _textFeatures,
  );

  static const TextStyle textCaption = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
    fontFeatures: _textFeatures,
  );

  static const TextStyle textCaptionBold = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w700,
    fontFeatures: _textFeatures,
  );

  static const TextStyle textOverline = TextStyle(
    fontSize: 11,
    height: 16 / 11,
    fontWeight: FontWeight.w500,
    fontFeatures: _textFeatures,
  );

  static const TextStyle textMicro = TextStyle(
    fontSize: 10,
    height: 14 / 10,
    fontWeight: FontWeight.w500,
    fontFeatures: _textFeatures,
  );

  // ── Числа ────────────────────────────────────────────────

  static const TextStyle numberDisplay = TextStyle(
    fontSize: 40,
    height: 48 / 40,
    fontWeight: FontWeight.w900,
    fontFeatures: _numberFeatures,
  );

  static const TextStyle numberHero = TextStyle(
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w700,
    fontFeatures: _numberFeatures,
  );

  static const TextStyle numberLarge = TextStyle(
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w600,
    fontFeatures: _numberFeatures,
  );

  static const TextStyle numberMedium = TextStyle(
    fontSize: 18,
    height: 26 / 18,
    fontWeight: FontWeight.w600,
    fontFeatures: _numberFeatures,
  );

  static const TextStyle numberSmall = TextStyle(
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w500,
    fontFeatures: _numberFeatures,
  );

  static const TextStyle numberCaption = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    fontFeatures: _numberFeatures,
  );

  static const TextStyle numberMicro = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    fontFeatures: _numberFeatures,
  );

  // ── Кнопки ────────────────────────────────────────────────

  static const TextStyle button = TextStyle(
    fontSize: 16,
    height: 20 / 16,
    fontWeight: FontWeight.w600,
    fontFeatures: _textFeatures,
  );

  static const TextStyle buttonSmall = TextStyle(
    fontSize: 14,
    height: 18 / 14,
    fontWeight: FontWeight.w500,
    fontFeatures: _textFeatures,
  );
}
