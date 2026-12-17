import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/weather_cubit.dart';
import 'cubit/weather_state.dart';
import 'screens/error_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'services/alerts_api.dart';
import 'services/city_store.dart';
import 'services/location_service.dart';
import 'services/personality.dart';
import 'services/purchase_service.dart';
import 'services/weather_api.dart';
import 'theme/metro_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final purchaseService = PurchaseService();
  final personalitySettings = PersonalitySettings();
  final metroThemeSettings = MetroThemeSettings();
  // Never blocks startup: any store failure just leaves the app free tier.
  unawaited(purchaseService.initialize());
  unawaited(personalitySettings.load());
  unawaited(metroThemeSettings.load());
  runApp(WeatherApp(
    purchaseService: purchaseService,
    personalitySettings: personalitySettings,
    metroThemeSettings: metroThemeSettings,
  ));
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({
    super.key,
    required this.purchaseService,
    required this.personalitySettings,
    required this.metroThemeSettings,
  });

  final PurchaseService purchaseService;
  final PersonalitySettings personalitySettings;
  final MetroThemeSettings metroThemeSettings;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<PurchaseService>.value(value: purchaseService),
        RepositoryProvider<PersonalitySettings>.value(
            value: personalitySettings),
        RepositoryProvider<MetroThemeSettings>.value(value: metroThemeSettings),
      ],
      child: BlocProvider(
        create: (_) => WeatherCubit(
          api: WeatherApi(),
          alertsApi: AlertsApi(),
          locationService: LocationService(),
          store: CityStore(),
        ),
        child: ValueListenableBuilder<MetroPrefs>(
          valueListenable: metroThemeSettings.prefs,
          builder: (context, metroPrefs, _) {
            return MaterialApp(
              title: 'Chance of Bananas',
              debugShowCheckedModeBanner: false,
              theme: metroThemeData(metroPrefs),
              home: const AppRoot(),
            );
          },
        ),
      ),
    );
  }
}

/// Picks the right screen: splash while loading, error when nothing loaded,
/// onboarding on first launch, then the city list.
class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  final _store = CityStore();
  bool _onboardingSeen = false;
  bool _checkedOnboarding = false;

  @override
  void initState() {
    super.initState();
    _init();
    context.read<WeatherCubit>().loadAll();
  }

  Future<void> _init() async {
    final seen = await _store.onboardingSeen();
    if (mounted) {
      setState(() {
        _onboardingSeen = seen;
        _checkedOnboarding = true;
      });
    }
  }

  Future<void> _finishOnboarding() async {
    await _store.markOnboardingSeen();
    if (mounted) {
      setState(() => _onboardingSeen = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WeatherCubit, WeatherState>(
      builder: (context, state) {
        if (state is WeatherLoading ||
            state is WeatherInitial ||
            !_checkedOnboarding) {
          return const SplashScreen();
        }
        if (state is WeatherError) {
          return ErrorScreen(
            message: state.message,
            onRetry: () => context.read<WeatherCubit>().loadAll(),
          );
        }
        if (state is WeatherLoaded) {
          if (!_onboardingSeen) {
            return OnboardingScreen(onDone: _finishOnboarding);
          }
          return const HomeScreen();
        }
        return const SplashScreen();
      },
    );
  }
}
