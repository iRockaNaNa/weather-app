import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/weather_cubit.dart';
import '../cubit/weather_state.dart';
import '../models/weather.dart';
import '../models/weather_codes.dart';
import '../services/alerts_api.dart';
import '../services/premium.dart';
import '../services/purchase_service.dart';
import '../widgets/hourly_strip.dart';
import '../widgets/personality_line.dart';
import '../theme/metro_theme.dart';
import '../widgets/weather_art.dart';
import 'paywall_screen.dart';

/// Full-screen detail for one city, swipable between cities.
/// Metro pivot inside each city: now / hourly / 10-day.
class CityDetailScreen extends StatefulWidget {
  const CityDetailScreen({super.key, required this.initialIndex});

  final int initialIndex;

  @override
  State<CityDetailScreen> createState() => _CityDetailScreenState();
}

class _CityDetailScreenState extends State<CityDetailScreen> {
  late final PageController _pageController;
  late int _pageIndex;

  @override
  void initState() {
    super.initState();
    _pageIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WeatherCubit, WeatherState>(
      builder: (context, state) {
        if (state is! WeatherLoaded) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final cities = state.cities;
        final safeIndex =
            cities.isEmpty ? 0 : _pageIndex.clamp(0, cities.length - 1).toInt();
        return Scaffold(
          body: PageView.builder(
            controller: _pageController,
            itemCount: cities.length,
            onPageChanged: (i) => setState(() => _pageIndex = i),
            itemBuilder: (context, index) {
              return _CityDetailPage(
                data: cities[index],
                pageIndex: index,
                pageCount: cities.length,
                currentPage: safeIndex,
              );
            },
          ),
        );
      },
    );
  }
}

/// One city page, Metro style: small-caps app title, big light city
/// name, then a Windows Phone pivot — now / hourly / 10-day.
/// Swipe sideways still moves between cities; pivot headers are taps.
class _CityDetailPage extends StatefulWidget {
  const _CityDetailPage({
    required this.data,
    required this.pageIndex,
    required this.pageCount,
    required this.currentPage,
  });

  final WeatherData data;
  final int pageIndex;
  final int pageCount;
  final int currentPage;

  @override
  State<_CityDetailPage> createState() => _CityDetailPageState();
}

class _CityDetailPageState extends State<_CityDetailPage> {
  int _pivotIndex = 0;

  WeatherData get data => widget.data;

  @override
  Widget build(BuildContext context) {
    final palette = context.metro;
    final today = DateTime.now();
    return Container(
      color: palette.background,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back),
                    color: palette.foreground,
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                  ),
                  const MetroAppTitle(),
                ],
              ),
              Text(
                data.city.name.toLowerCase(),
                style: TextStyle(
                  color: palette.foreground,
                  fontSize: 52,
                  fontWeight: FontWeight.w200,
                  height: 1.05,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                DateFormats.mediumDate(today),
                style: TextStyle(color: palette.muted, fontSize: 15),
              ),
              const SizedBox(height: 10),
              MetroPivot(
                labels: const ['now', 'hourly', '10-day'],
                selectedIndex: _pivotIndex,
                onSelected: (i) => setState(() => _pivotIndex = i),
              ),
              const SizedBox(height: 16),
              if (_pivotIndex == 0) _buildNow(context),
              if (_pivotIndex == 1) _buildHourly(context),
              if (_pivotIndex == 2) _buildTenDay(context, today),
              const SizedBox(height: 24),
              if (widget.pageCount > 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(widget.pageCount, (i) {
                    final active = i == widget.currentPage;
                    return Container(
                      width: active ? 22 : 9,
                      height: 9,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      color: active
                          ? palette.accent
                          : palette.muted.withValues(alpha: 0.4),
                    );
                  }),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNow(BuildContext context) {
    final palette = context.metro;
    final style = styleForCode(
      data.current.weatherCode,
      data.current.isDay,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              '${data.current.temperature.round()}°',
              style: TextStyle(
                color: palette.foreground,
                fontSize: 120,
                fontWeight: FontWeight.w200,
                height: 1.0,
              ),
            ),
            const Spacer(),
            WeatherArt(kind: style.art, size: 130),
          ],
        ),
        Text(
          style.label,
          style: TextStyle(
            color: palette.accent,
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Feels like ${data.current.feelsLike.round()}°',
          style: TextStyle(color: palette.muted, fontSize: 16),
        ),
        const SizedBox(height: 12),
        PersonalityLine(data: data),
        _AlertsSection(data: data),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: StatCell(
                icon: Icons.wb_sunny_outlined,
                value: data.daily.isNotEmpty
                    ? data.daily.first.uvIndexMax.toStringAsFixed(0)
                    : '—',
                label: 'UV index',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatCell(
                icon: Icons.air,
                value: '${data.current.windSpeed.toStringAsFixed(1)} m/h',
                label: 'Wind',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatCell(
                icon: Icons.water_drop_outlined,
                value: '${data.current.humidity}%',
                label: 'Humidity',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        HourlyStrip(hourly: data.hourly),
      ],
    );
  }

  Widget _buildHourly(BuildContext context) {
    final palette = context.metro;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HourlyStrip(hourly: data.hourly),
        const SizedBox(height: 16),
        for (var i = 0; i < data.hourly.length; i++) ...[
          Container(
            color: palette.tile,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 76,
                  child: Text(
                    i == 0 ? 'now' : DateFormats.hourLabel(data.hourly[i].time),
                    style: TextStyle(
                      color: i == 0 ? palette.accent : palette.foreground,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                WeatherArt(
                  kind: styleForCode(data.hourly[i].weatherCode, true).art,
                  size: 34,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    shortLabelForCode(data.hourly[i].weatherCode),
                    style: TextStyle(color: palette.muted, fontSize: 15),
                  ),
                ),
                Text(
                  '${data.hourly[i].temperature.round()}°',
                  style: TextStyle(
                    color: palette.foreground,
                    fontSize: 20,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
        ],
      ],
    );
  }

  Widget _buildTenDay(BuildContext context, DateTime today) {
    final palette = context.metro;
    return ValueListenableBuilder<bool>(
      valueListenable: context.read<PurchaseService>().isPremium,
      builder: (context, isPremium, _) {
        if (!isPremium) return _lockedForecastCard(context);
        return Column(
          children: [
            for (final d in data.daily) ...[
              Container(
                color: palette.tile,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    SizedBox(
                      width: 76,
                      child: Text(
                        DateFormats.dayLabel(d.date, today),
                        style: TextStyle(
                          color: palette.foreground,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    WeatherArt(
                      kind: styleForCode(d.weatherCode, true).art,
                      size: 34,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        shortLabelForCode(d.weatherCode),
                        style: TextStyle(color: palette.muted, fontSize: 15),
                      ),
                    ),
                    Text(
                      '${d.tempMin.round()}°',
                      style: TextStyle(color: palette.muted, fontSize: 16),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${d.tempMax.round()}°',
                      style: TextStyle(
                        color: palette.foreground,
                        fontSize: 20,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
            ],
          ],
        );
      },
    );
  }

  /// Shown instead of the 10-day forecast for free users: a locked state
  /// with an upgrade prompt, never a blank area.
  Widget _lockedForecastCard(BuildContext context) {
    return _LockedCard(
      icon: Icons.lock_outline,
      title: '10-day forecast',
      message: 'Premium unlocks the full 10-day forecast.',
    );
  }
}

/// Flat Metro locked-feature tile with an upgrade prompt.
class _LockedCard extends StatelessWidget {
  const _LockedCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = context.metro;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      color: palette.tile,
      child: Column(
        children: [
          Icon(icon, color: palette.accent, size: 36),
          const SizedBox(height: 10),
          Text(
            title,
            style: TextStyle(
              color: palette.foreground,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.muted, fontSize: 15),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => PaywallScreen.open(
              context,
              context.read<PurchaseService>(),
            ),
            child: const Text('See Premium'),
          ),
        ],
      ),
    );
  }
}

/// Severe-weather alerts for this city (National Weather Service).
///
/// Free users see a locked card. Premium users with no active alerts
/// see nothing at all — alerts only appear when there is something
/// to warn about.
class _AlertsSection extends StatelessWidget {
  const _AlertsSection({required this.data});

  final WeatherData data;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: context.read<PurchaseService>().isPremium,
      builder: (context, isPremium, _) {
        if (PremiumRules.isAlertsLocked(isPremium: isPremium)) {
          return Column(
            children: [
              const SizedBox(height: 16),
              _lockedAlertsCard(context),
            ],
          );
        }
        if (data.alerts.isEmpty) return const SizedBox.shrink();
        return Column(
          children: [
            const SizedBox(height: 16),
            for (final alert in data.alerts) ...[
              _AlertCard(alert: alert),
              const SizedBox(height: 10),
            ],
          ],
        );
      },
    );
  }

  Widget _lockedAlertsCard(BuildContext context) {
    return const _LockedCard(
      icon: Icons.warning_amber_rounded,
      title: 'Severe weather alerts',
      message: 'Premium unlocks official severe-weather alerts for this city.',
    );
  }
}

/// One alert: event name + expiry on top, tap to read the full text
/// and what to do.
class _AlertCard extends StatefulWidget {
  const _AlertCard({required this.alert});

  final WeatherAlert alert;

  @override
  State<_AlertCard> createState() => _AlertCardState();
}

class _AlertCardState extends State<_AlertCard> {
  bool _expanded = false;

  Color get _severityColor {
    switch (widget.alert.severity.toLowerCase()) {
      case 'extreme':
        return const Color(0xFFFF5252);
      case 'severe':
        return const Color(0xFFFF9800);
      case 'moderate':
        return const Color(0xFFFFC107);
      case 'minor':
        return const Color(0xFFFFEB3B);
      default:
        return const Color(0xFFB3B3B3);
    }
  }

  String get _endsLabel {
    final expires = widget.alert.expires;
    if (expires == null) return '';
    final now = DateTime.now();
    final sameDay = expires.year == now.year &&
        expires.month == now.month &&
        expires.day == now.day;
    if (sameDay) return 'Ends ${DateFormats.hourLabel(expires)}';
    return 'Ends ${DateFormats.mediumDate(expires)} '
        '${DateFormats.hourLabel(expires)}';
  }

  @override
  Widget build(BuildContext context) {
    final alert = widget.alert;
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: context.metro.tile,
          border: Border(
            left: BorderSide(color: _severityColor, width: 5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded,
                    color: _severityColor, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    alert.event,
                    style: TextStyle(
                      color: context.metro.foreground,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: context.metro.muted,
                ),
              ],
            ),
            if (_endsLabel.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                _endsLabel,
                style: TextStyle(
                  color: context.metro.muted,
                  fontSize: 13,
                ),
              ),
            ],
            if (alert.headline.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                alert.headline,
                style: TextStyle(
                  color: context.metro.foreground,
                  fontSize: 14,
                ),
              ),
            ],
            if (_expanded) ...[
              if (alert.description.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  alert.description,
                  style: TextStyle(
                    color: context.metro.muted,
                    fontSize: 14,
                  ),
                ),
              ],
              if (alert.instruction.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  'What to do:',
                  style: TextStyle(
                    color: context.metro.foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  alert.instruction,
                  style: TextStyle(
                    color: context.metro.muted,
                    fontSize: 14,
                  ),
                ),
              ],
              if (alert.area.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  'Areas: ${alert.area}',
                  style: TextStyle(
                    color: context.metro.muted,
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
