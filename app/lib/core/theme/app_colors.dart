import 'package:flutter/material.dart';

/// Centralized color tokens (semantic naming) from the AniDraw redesign
class AppColors {
  static const primary = Color(0xFF2563EB);
  static const primaryDark = Color(0xFF1741A6);
  static const secondary = Color(0xFFDCE9FF);
  static const accent = Color(0xFFFFC531);
  static const accentDark = Color(0xFFC98F00);
  static const background = Color(0xFFEAF3FF);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFF3F8FF);
  static const itemSurface = Color(0xFFF8F9FD);

  static const textPrimary = Color(0xFF14224A);
  static const textSecondary = Color(0xFF4A5878);
  static const textOnPrimary = Color(0xFFFFFFFF);
  static const border = Color(0xFFCFE0FB);
  static const borderDashed = Color(0xFF8AAAE5);
  static const disabled = Color(0xFFE3E8F2);
  static const onDisabled = Color(0xFF45506B);
  static const scrim = Color(0x9914224A);
  static const focus = Color(0xFFB45309);

  static const success = Color(0xFF15803D);
  static const successDark = Color(0xFF0F5C2C);
  static const successTint = Color(0xFFDDF3DF);
  static const error = Color(0xFFB91C1C);

  // Points pill and stars
  static const pointsSurface = Color(0xFFFFF3C4);
  static const pointsBorder = Color(0xFFF2C94C);
  static const pointsText = Color(0xFF7A4B00);
  static const pointsIcon = Color(0xFFB45309);
  static const star = Color(0xFFB87700);
  static const starEmpty = Color(0xFF6F7C9B);

  // Decorative tints (icon tiles and animal circles)
  static const tintBlue = Color(0xFFDCEBFF);
  static const tintYellow = Color(0xFFFFF0BF);
  static const onTintYellow = Color(0xFF92600A);
  static const tintCream = Color(0xFFFFF7DC);
  static const tintPurple = Color(0xFFEDE4FF);
  static const onTintPurple = Color(0xFF6D28D9);
  static const tintOrange = Color(0xFFFFE4D1);
  static const onTintOrange = Color(0xFFC2410C);
  static const tintTeal = Color(0xFFD9F5F2);
  static const tintGreen = Color(0xFFE3F4DC);

  // Item rarity badges
  static const rarityCommon = Color(0xFFE8ECF4);
  static const onRarityCommon = Color(0xFF3F4A63);
  static const rarityLegendary = Color(0xFFFFEDB8);
  static const onRarityEpic = Color(0xFF5B21B6);

  // Leaderboard podium
  static const podiumFirst = Color(0xFFFFD24A);
  static const podiumSecond = Color(0xFFCBD5E8);
  static const podiumThird = Color(0xFFF7B67A);

  // Legacy result tokens, removed once every screen is migrated
  static const headerTint = background;
  static const scorePill = pointsSurface;
  static const statCard = surface;
  static const textNavy = textPrimary;
  static const textNavyMuted = textPrimary;
}
