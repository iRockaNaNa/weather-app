import 'package:material_ui/material_ui.dart';

import '../models/weather_codes.dart';
import '../theme/metro_theme.dart';
import '../widgets/weather_art.dart';

/// First screen, Metro style: flat background, small-caps app title,
/// big light lowercase wordmark, accent spinner.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.metro;
    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MetroAppTitle(),
              const Spacer(flex: 2),
              const WeatherArt(
                kind: WeatherArtKind.partlyDay,
                size: 170,
              ),
              const SizedBox(height: 12),
              Text(
                'chance of\nbananas',
                style: TextStyle(
                  color: palette.foreground,
                  fontSize: 56,
                  fontWeight: FontWeight.w200,
                  height: 1.05,
                ),
              ),
              const Spacer(flex: 3),
              CircularProgressIndicator(
                color: palette.accent,
                strokeWidth: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
