import 'package:material_ui/material_ui.dart';

import '../models/weather_codes.dart';
import '../theme/metro_theme.dart';
import '../widgets/weather_art.dart';

/// Friendly error screen, Metro style: flat background, big light
/// "opps!", square accent retry button.
class ErrorScreen extends StatelessWidget {
  const ErrorScreen({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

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
              const Spacer(),
              Text(
                'opps!',
                style: TextStyle(
                  color: palette.foreground,
                  fontSize: 64,
                  fontWeight: FontWeight.w200,
                ),
              ),
              const SizedBox(height: 16),
              Stack(
                alignment: Alignment.center,
                children: [
                  const WeatherArt(
                    kind: WeatherArtKind.cloudy,
                    size: 190,
                  ),
                  Icon(
                    Icons.close,
                    color: palette.accent,
                    size: 56,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                message,
                style: TextStyle(
                  color: palette.muted,
                  fontSize: 17,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: onRetry,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Try again', style: TextStyle(fontSize: 17)),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
