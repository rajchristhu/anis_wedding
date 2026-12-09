import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';

/// Name of the developer shown in the watermark.
const String developerName = 'Maria Christhu Rajan';

/// A faint "Developed by" credit pinned to the bottom of the screen.
class DeveloperWatermark extends StatelessWidget {
  /// Creates the watermark.
  const DeveloperWatermark({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Semantics(
        label: 'Developed by $developerName',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Palette.night.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'DEVELOPED BY  ',
                  style: TextStyle(
                    fontFamily: Fonts.caps,
                    fontSize: 8,
                    letterSpacing: 1.5,
                    color: Palette.champagne.withValues(alpha: 0.6),
                  ),
                ),
                TextSpan(
                  text: developerName,
                  style: TextStyle(
                    fontFamily: Fonts.script,
                    fontSize: 15,
                    color: Palette.gold.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
