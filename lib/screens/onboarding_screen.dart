import 'package:material_ui/material_ui.dart';

import '../models/weather_codes.dart';
import '../theme/metro_theme.dart';
import '../widgets/weather_art.dart';

/// Onboarding, Metro style: flat background, big light lowercase
/// headline, square accent arrow tile to continue (first launch only).
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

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
                size: 200,
              ),
              const SizedBox(height: 16),
              Text(
                'weather',
                style: TextStyle(
                  color: palette.foreground,
                  fontSize: 64,
                  fontWeight: FontWeight.w200,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Discover the weather in your city\nand plan your day correctly',
                style: TextStyle(
                  color: palette.muted,
                  fontSize: 18,
                  height: 1.4,
                ),
              ),
              const Spacer(flex: 3),
              Row(
                children: [
                  _dot(context, true),
                  const SizedBox(width: 8),
                  _dot(context, false),
                  const SizedBox(width: 8),
                  _dot(context, false),
                  const Spacer(),
                  GestureDetector(
                    onTap: onDone,
                    child: Container(
                      width: 72,
                      height: 72,
                      color: palette.accent,
                      child: Icon(
                        Icons.arrow_forward,
                        color: palette.onAccent,
                        size: 34,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(BuildContext context, bool active) {
    final palette = context.metro;
    return Container(
      width: 12,
      height: 12,
      color: active ? palette.accent : palette.tile,
    );
  }
}
