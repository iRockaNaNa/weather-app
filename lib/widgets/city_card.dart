import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/weather.dart';
import '../models/weather_codes.dart';
import '../services/purchase_service.dart';
import '../theme/metro_theme.dart';
import 'weather_art.dart';

/// One city as a Metro Live Tile: flat color, square corners, big
/// light temperature, city name at the bottom like a Windows Phone
/// tile label. The GPS city wears the user's accent color; saved
/// cities wear a flat color from their weather.
class CityCard extends StatelessWidget {
  const CityCard({
    super.key,
    required this.data,
    required this.onTap,
    this.onLongPress,
  });

  final WeatherData data;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final palette = context.metro;
    final style = styleForCode(
      data.current.weatherCode,
      data.current.isDay,
    );
    final tileColor =
        data.city.isCurrentLocation ? palette.accent : style.gradient.last;
    final ink =
        tileColor.computeLuminance() > 0.35 ? Colors.black : Colors.white;
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        color: tileColor,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 8, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${data.current.temperature.round()}°',
                      style: TextStyle(
                        color: ink,
                        fontSize: 64,
                        fontWeight: FontWeight.w200,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      style.label,
                      style: TextStyle(
                        color: ink.withValues(alpha: 0.85),
                        fontSize: 16,
                      ),
                    ),
                    ValueListenableBuilder<bool>(
                      valueListenable:
                          context.read<PurchaseService>().isPremium,
                      builder: (context, isPremium, _) {
                        if (!isPremium || data.alerts.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            color: const Color(0xFFD32F2F),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.warning_amber_rounded,
                                  color: Colors.white,
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    '${data.alerts.length} alert${data.alerts.length == 1 ? '' : 's'}',
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      data.city.name,
                      style: TextStyle(
                        color: ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              WeatherArt(kind: style.art, size: 104),
            ],
          ),
        ),
      ),
    );
  }
}
