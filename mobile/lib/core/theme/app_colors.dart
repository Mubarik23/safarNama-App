import 'package:flutter/material.dart';

/// Editorial Design Tokens ported directly from SafarNama PK `css/variables.css`.
/// Light: Warm Bone Linen (#F6F4EE) + Deep Ink (#191816) + Alpine Pine (#1B4332)
/// Dark:  Warm Charcoal (#141311) + Warm Bone (#EDE8DC) + Luminous Pine (#2D6A4F)
@immutable
class EditorialPalette extends ThemeExtension<EditorialPalette> {
  final Color bgPage;
  final Color bgCard;
  final Color bgElevated;
  final Color bgDarker;
  final Color primary;
  final Color primarySubtle;
  final Color gold;
  final Color goldTint;
  final Color ruby;
  final Color rubyTint;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textInverse;
  final Color borderSubtle;
  final Color borderStrong;

  const EditorialPalette({
    required this.bgPage,
    required this.bgCard,
    required this.bgElevated,
    required this.bgDarker,
    required this.primary,
    required this.primarySubtle,
    required this.gold,
    required this.goldTint,
    required this.ruby,
    required this.rubyTint,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textInverse,
    required this.borderSubtle,
    required this.borderStrong,
  });

  static const light = EditorialPalette(
    bgPage: Color(0xFFF6F4EE),
    bgCard: Color(0xFFFFFFFF),
    bgElevated: Color(0xFFEDE8DC),
    bgDarker: Color(0xFFEFECE3),
    primary: Color(0xFF1B4332),
    primarySubtle: Color(0xFFE8EFEA),
    gold: Color(0xFF8C6D37),
    goldTint: Color(0xFFF5EFE4),
    ruby: Color(0xFF8C3B2D),
    rubyTint: Color(0xFFF8ECE9),
    textPrimary: Color(0xFF191816),
    textSecondary: Color(0xFF4A463F),
    textMuted: Color(0xFF6E695E),
    textInverse: Color(0xFFF6F4EE),
    borderSubtle: Color(0xFFDCD6C8),
    borderStrong: Color(0xFF191816),
  );

  static const dark = EditorialPalette(
    bgPage: Color(0xFF141311),
    bgCard: Color(0xFF1A1916),
    bgElevated: Color(0xFF24221D),
    bgDarker: Color(0xFF0E0D0B),
    primary: Color(0xFF2D6A4F),
    primarySubtle: Color(0xFF193326),
    gold: Color(0xFFC29B4A),
    goldTint: Color(0xFF2A2416),
    ruby: Color(0xFFB85340),
    rubyTint: Color(0xFF2C1814),
    textPrimary: Color(0xFFEDE8DC),
    textSecondary: Color(0xFFABA496),
    textMuted: Color(0xFF7E786B),
    textInverse: Color(0xFF141311),
    borderSubtle: Color(0xFF2C2923),
    borderStrong: Color(0xFFEDE8DC),
  );

  @override
  EditorialPalette copyWith({
    Color? bgPage,
    Color? bgCard,
    Color? bgElevated,
    Color? bgDarker,
    Color? primary,
    Color? primarySubtle,
    Color? gold,
    Color? goldTint,
    Color? ruby,
    Color? rubyTint,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? textInverse,
    Color? borderSubtle,
    Color? borderStrong,
  }) {
    return EditorialPalette(
      bgPage: bgPage ?? this.bgPage,
      bgCard: bgCard ?? this.bgCard,
      bgElevated: bgElevated ?? this.bgElevated,
      bgDarker: bgDarker ?? this.bgDarker,
      primary: primary ?? this.primary,
      primarySubtle: primarySubtle ?? this.primarySubtle,
      gold: gold ?? this.gold,
      goldTint: goldTint ?? this.goldTint,
      ruby: ruby ?? this.ruby,
      rubyTint: rubyTint ?? this.rubyTint,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      textInverse: textInverse ?? this.textInverse,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderStrong: borderStrong ?? this.borderStrong,
    );
  }

  @override
  EditorialPalette lerp(ThemeExtension<EditorialPalette>? other, double t) {
    if (other is! EditorialPalette) return this;
    return EditorialPalette(
      bgPage: Color.lerp(bgPage, other.bgPage, t)!,
      bgCard: Color.lerp(bgCard, other.bgCard, t)!,
      bgElevated: Color.lerp(bgElevated, other.bgElevated, t)!,
      bgDarker: Color.lerp(bgDarker, other.bgDarker, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primarySubtle: Color.lerp(primarySubtle, other.primarySubtle, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldTint: Color.lerp(goldTint, other.goldTint, t)!,
      ruby: Color.lerp(ruby, other.ruby, t)!,
      rubyTint: Color.lerp(rubyTint, other.rubyTint, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textInverse: Color.lerp(textInverse, other.textInverse, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
    );
  }
}

extension EditorialContext on BuildContext {
  EditorialPalette get palette =>
      Theme.of(this).extension<EditorialPalette>() ?? EditorialPalette.light;
}
