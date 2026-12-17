import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

import '../cubit/weather_cubit.dart';
import '../cubit/weather_state.dart';
import '../models/weather.dart';
import '../services/premium.dart';
import '../services/purchase_service.dart';
import '../theme/metro_theme.dart';
import '../widgets/city_card.dart';
import '../widgets/personality_line.dart';
import 'city_detail_screen.dart';
import 'paywall_screen.dart';
import 'radar_screen.dart';
import 'settings_screen.dart';

/// Home, Metro style: small-caps app title, big light "weather"
/// header, square search field, city Live Tiles.
/// Long-press a tile to remove that city.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  List<City> _searchResults = [];
  bool _searching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _runSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    setState(() => _searching = true);
    final results = await context.read<WeatherCubit>().searchCities(query);
    if (!mounted) return;
    setState(() {
      _searching = false;
      _searchResults = results;
    });
  }

  Future<void> _openSearchedCity(City city) async {
    setState(() => _searchResults = []);
    _searchController.clear();
    final cubit = context.read<WeatherCubit>();
    final purchaseService = context.read<PurchaseService>();
    // Free tier: one location total. The GPS city counts as that one
    // location when it is showing, so a free user with GPS can't add a
    // saved city. A city that is already saved can always be opened.
    final stateBefore = cubit.state;
    if (stateBefore is WeatherLoaded) {
      final savedCount =
          stateBefore.cities.where((w) => !w.city.isCurrentLocation).length;
      final hasGpsCity =
          stateBefore.cities.any((w) => w.city.isCurrentLocation);
      final alreadySaved = stateBefore.cities.any((w) => w.city.id == city.id);
      if (!alreadySaved &&
          !PremiumRules.canAddCity(
            savedCityCount: savedCount,
            hasGpsCity: hasGpsCity,
            isPremium: purchaseService.isPremium.value,
          )) {
        if (mounted) PaywallScreen.open(context, purchaseService);
        return;
      }
    }
    await cubit.addCity(city);
    if (!mounted) return;
    final state = cubit.state;
    if (state is WeatherLoaded) {
      final index = state.cities.indexWhere((w) => w.city.id == city.id);
      if (index >= 0) _openDetail(index);
    }
  }

  void _openDetail(int index) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CityDetailScreen(initialIndex: index),
      ),
    );
  }

  /// Live radar, centered on the GPS city when there is one,
  /// otherwise on the first saved city. Free for everyone.
  void _openRadar(List<WeatherData> cities) {
    final gps = cities.where((w) => w.city.isCurrentLocation).firstOrNull;
    final target = gps?.city ?? cities.first.city;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RadarScreen(
          latitude: target.latitude,
          longitude: target.longitude,
          cityName: target.displayName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.metro;
    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: BlocBuilder<WeatherCubit, WeatherState>(
          builder: (context, state) {
            if (state is! WeatherLoaded) {
              return const Center(child: CircularProgressIndicator());
            }
            final cities = state.cities;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const MetroAppTitle(),
                      Text(
                        'weather',
                        style: TextStyle(
                          fontSize: 56,
                          fontWeight: FontWeight.w200,
                          height: 1.05,
                          color: palette.foreground,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _PremiumButton(),
                          const Spacer(),
                          IconButton(
                            onPressed: () => _openRadar(cities),
                            icon: const Icon(Icons.radar),
                            color: palette.accent,
                            tooltip: 'Live radar',
                          ),
                          IconButton(
                            onPressed: () =>
                                context.read<WeatherCubit>().retryLocation(),
                            icon: const Icon(Icons.my_location),
                            color: palette.accent,
                            tooltip: 'Use my location',
                          ),
                          IconButton(
                            onPressed: () => SettingsScreen.open(context),
                            icon: const Icon(Icons.settings),
                            color: palette.accent,
                            tooltip: 'Settings',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: TextField(
                    controller: _searchController,
                    style: TextStyle(color: palette.foreground),
                    textInputAction: TextInputAction.search,
                    onSubmitted: _runSearch,
                    decoration: InputDecoration(
                      hintText: 'Search for a city...',
                      prefixIcon: Icon(Icons.search, color: palette.muted),
                      suffixIcon: _searching
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : null,
                      filled: true,
                      fillColor: palette.tile,
                      hintStyle: TextStyle(color: palette.muted),
                      border: const OutlineInputBorder(
                        borderRadius: BorderRadius.zero,
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.zero,
                        borderSide: BorderSide(color: palette.accent, width: 2),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                if (_searchResults.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    decoration: BoxDecoration(
                      color: palette.tile,
                      border: Border.all(color: palette.accent, width: 1),
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _searchResults.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final c = _searchResults[i];
                        return ListTile(
                          leading: Icon(
                            Icons.location_on_outlined,
                            color: palette.accent,
                          ),
                          title: Text(c.name),
                          subtitle: Text(
                            [c.admin1, c.country]
                                .where((e) => e != null && e.isNotEmpty)
                                .join(', '),
                          ),
                          onTap: () => _openSearchedCity(c),
                        );
                      },
                    ),
                  ),
                if (!state.locationAvailable)
                  Container(
                    margin: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: palette.tile,
                      border: Border(
                        left: BorderSide(color: palette.accent, width: 4),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.location_off,
                          size: 18,
                          color: palette.accent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Location is off — showing saved cities.',
                            style: TextStyle(
                              fontSize: 14,
                              color: palette.foreground,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            await Geolocator.openAppSettings();
                          },
                          child: const Text('Enable'),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => context.read<WeatherCubit>().refresh(),
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      // One extra slot for the dialogue line, shown right
                      // under the GPS city card (or the first card when
                      // there is no GPS city). The line itself renders
                      // nothing for free users or when the toggle is off.
                      itemCount: cities.length + 1,
                      itemBuilder: (context, index) {
                        final gpsIndex =
                            cities.indexWhere((w) => w.city.isCurrentLocation);
                        final dialogueIndex =
                            (gpsIndex >= 0 ? gpsIndex : 0) + 1;
                        if (index == dialogueIndex) {
                          return PersonalityLine(
                            data: cities[dialogueIndex - 1],
                          );
                        }
                        final data =
                            cities[index > dialogueIndex ? index - 1 : index];
                        return CityCard(
                          data: data,
                          onTap: () => _openDetail(index),
                          onLongPress: data.city.isCurrentLocation
                              ? null
                              : () async {
                                  await context
                                      .read<WeatherCubit>()
                                      .removeCity(data.city);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content:
                                            Text('Removed ${data.city.name}'),
                                      ),
                                    );
                                  }
                                },
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Header button: a gold star when Premium, otherwise an "Upgrade" button
/// that opens the paywall.
class _PremiumButton extends StatelessWidget {
  const _PremiumButton();

  @override
  Widget build(BuildContext context) {
    final service = context.read<PurchaseService>();
    return ValueListenableBuilder<bool>(
      valueListenable: service.isPremium,
      builder: (context, isPremium, _) {
        if (isPremium) {
          return Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Icon(Icons.star, color: context.metro.accent),
          );
        }
        final palette = context.metro;
        return FilledButton.icon(
          onPressed: () => PaywallScreen.open(context, service),
          icon: const Icon(Icons.star_outline, size: 18),
          label: const Text('Premium'),
          style: FilledButton.styleFrom(
            backgroundColor: palette.accent,
            foregroundColor: palette.onAccent,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            minimumSize: const Size(0, 36),
          ),
        );
      },
    );
  }
}
