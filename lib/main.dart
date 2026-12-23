import 'package:material_ui/material_ui.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'invitation_page.dart';
import 'theme/palette.dart';

void main() {
  // Reveal animations should react quickly while scrolling.
  VisibilityDetectorController.instance.updateInterval = const Duration(
    milliseconds: 80,
  );
  runApp(const WeddingApp());
}

/// Venkatesh & Shynica's wedding invitation.
class WeddingApp extends StatelessWidget {
  /// Creates the app.
  const WeddingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Venkatesh & Shynica · Wedding Invitation',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: Palette.gold,
          secondary: Palette.rose,
          surface: Palette.maroon,
          onPrimary: Palette.maroon,
          onSurface: Palette.ivory,
        ),
        fontFamily: Fonts.serif,
        scaffoldBackgroundColor: Palette.night,
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: Palette.gold,
          selectionColor: Palette.gold.withValues(alpha: 0.3),
        ),
      ),
      home: const InvitationPage(),
    );
  }
}
