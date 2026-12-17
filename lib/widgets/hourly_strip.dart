import 'package:material_ui/material_ui.dart';

import '../models/weather.dart';
import '../models/weather_codes.dart';
import '../theme/metro_theme.dart';
import 'weather_art.dart';

/// The next hours as a row of flat Metro tiles: time, mini art,
/// temperature. The "now" tile wears the accent color.
class HourlyStrip extends StatelessWidget {
  const HourlyStrip({
    super.key,
    required this.hourly,
  });

  final List<HourlyPoint> hourly;

  @override
  Widget build(BuildContext context) {
    final hours = hourly.take(12).toList();
    // The strip sizes to its content (never shorter than the original
    // 96) instead of forcing a fixed height: with a larger system
    // font size the time/temp labels grow, and a fixed 96px box
    // overflowed with a RenderFlex "OVERFLOW" banner. A horizontal
    // SingleChildScrollView + Row sizes its height to the tallest
    // hour column, so the temps stay fully visible at any font scale.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 96),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < hours.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              _HourTile(hour: hours[i], isNow: i == 0),
            ],
          ],
        ),
      ),
    );
  }
}

/// One hour tile in the strip: time label, mini art, temperature.
class _HourTile extends StatelessWidget {
  const _HourTile({required this.hour, required this.isNow});

  final HourlyPoint hour;
  final bool isNow;

  @override
  Widget build(BuildContext context) {
    final palette = context.metro;
    final style = styleForCode(hour.weatherCode, true);
    final bg = isNow ? palette.accent : palette.tile;
    final ink = isNow ? palette.onAccent : palette.foreground;
    final mutedInk =
        isNow ? palette.onAccent.withValues(alpha: 0.8) : palette.muted;
    return Container(
      color: bg,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isNow ? 'now' : DateFormats.hourLabel(hour.time),
            style: TextStyle(
              color: mutedInk,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          WeatherArt(kind: style.art, size: 40),
          const SizedBox(height: 6),
          Text(
            '${hour.temperature.round()}°',
            style: TextStyle(
              color: ink,
              fontSize: 20,
              fontWeight: FontWeight.w300,
            ),
          ),
        ],
      ),
    );
  }
}

/// One stat tile on the detail "now" pivot: big value, small label.
class StatCell extends StatelessWidget {
  const StatCell({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.metro;
    return Container(
      color: palette.tile,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: palette.accent, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: palette.foreground,
              fontSize: 20,
              fontWeight: FontWeight.w300,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: palette.muted,
              fontSize: 13,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
