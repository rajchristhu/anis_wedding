import 'package:material_ui/material_ui.dart';

/// Colours of the maroon-and-gold invitation.
abstract final class Palette {
  /// Deepest maroon, used for the page background edges.
  static const Color night = Color(0xFF1C0306);

  /// Main maroon background.
  static const Color maroon = Color(0xFF3A0810);

  /// Lighter wine red for cards and glows.
  static const Color wine = Color(0xFF6B1222);

  /// Rose red used for petals and the heart.
  static const Color rose = Color(0xFFC2364F);

  /// Soft blush pink.
  static const Color blush = Color(0xFFF4B6C2);

  /// Bright gold.
  static const Color gold = Color(0xFFE8C77A);

  /// Deep antique gold.
  static const Color goldDeep = Color(0xFFB8862F);

  /// Pale champagne gold.
  static const Color champagne = Color(0xFFF8E9C4);

  /// Ivory text colour.
  static const Color ivory = Color(0xFFFBF1DE);

  /// Metallic gold gradient used for text, borders and the seal.
  static const LinearGradient goldFoil = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFB8862F),
      Color(0xFFF8E9C4),
      Color(0xFFE8C77A),
      Color(0xFF9C6B1E),
      Color(0xFFF3DB9A),
    ],
    stops: [0, 0.3, 0.5, 0.75, 1],
  );
}

/// Font families bundled in assets/fonts.
abstract final class Fonts {
  /// Flowing script for headings.
  static const String script = 'GreatVibes';

  /// Readable calligraphy for the couple's names and monogram.
  static const String names = 'Parisienne';

  /// Engraved capitals for labels.
  static const String caps = 'Cinzel';

  /// Elegant serif for body text.
  static const String serif = 'Cormorant';
}

/// Text styles of the invitation.
abstract final class TextStyles {
  /// Large script heading.
  static const TextStyle script = TextStyle(
    fontFamily: Fonts.script,
    fontSize: 48,
    color: Palette.gold,
    height: 1.2,
  );

  /// Spaced capitals label.
  static const TextStyle caps = TextStyle(
    fontFamily: Fonts.caps,
    fontSize: 13,
    letterSpacing: 3,
    color: Palette.champagne,
  );

  /// Body serif.
  static const TextStyle body = TextStyle(
    fontFamily: Fonts.serif,
    fontSize: 19,
    color: Palette.ivory,
    height: 1.45,
  );
}
