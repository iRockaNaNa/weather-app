import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/weather_cubit.dart';
import '../cubit/weather_state.dart';
import '../services/personality.dart';
import '../services/purchase_service.dart';
import '../theme/metro_theme.dart';
import 'paywall_screen.dart';

/// Settings, Metro style: appearance (accent + background), Premium
/// state, plus the weather personality (Premium only).
///
/// Free users see the personality section as a locked card with an
/// upgrade prompt, same pattern as the locked forecast and radar.
/// Premium users get the "Snarky weather dialogue" toggle and, when it
/// is on, the personality picker with a live preview.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static void open(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final purchaseService = context.read<PurchaseService>();
    final palette = context.metro;
    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.foreground),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'settings',
          style: TextStyle(
            color: palette.foreground,
            fontSize: 34,
            fontWeight: FontWeight.w300,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            const _AppearanceSection(),
            const SizedBox(height: 28),
            const _PremiumRow(),
            const SizedBox(height: 20),
            Text(
              'weather personality',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w300,
                color: palette.foreground,
              ),
            ),
            const SizedBox(height: 8),
            ValueListenableBuilder<bool>(
              valueListenable: purchaseService.isPremium,
              builder: (context, isPremium, _) {
                if (!isPremium) return const _LockedPersonalityCard();
                return const _PersonalityControls();
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows "You're Premium" for Premium users, otherwise a button that
/// opens the paywall.
class _PremiumRow extends StatelessWidget {
  const _PremiumRow();

  @override
  Widget build(BuildContext context) {
    final service = context.read<PurchaseService>();
    return ValueListenableBuilder<bool>(
      valueListenable: service.isPremium,
      builder: (context, isPremium, _) {
        if (isPremium) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.metro.tile,
              border: Border(
                left: BorderSide(color: context.metro.accent, width: 5),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.star, color: context.metro.accent, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "You're Premium",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: context.metro.foreground,
                        ),
                      ),
                      Text(
                        'All features unlocked.',
                        style: TextStyle(
                          fontSize: 15,
                          color: context.metro.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => PaywallScreen.open(context, service),
            icon: const Icon(Icons.star_outline, size: 18),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Text('Get Premium', style: TextStyle(fontSize: 16)),
            ),
          ),
        );
      },
    );
  }
}

/// The dialogue toggle + personality picker, for Premium users only.
class _PersonalityControls extends StatelessWidget {
  const _PersonalityControls();

  @override
  Widget build(BuildContext context) {
    final settings = context.read<PersonalitySettings>();
    return ValueListenableBuilder<PersonalityPrefs>(
      valueListenable: settings.prefs,
      builder: (context, prefs, _) {
        final enabled = prefs.dialogueEnabled ?? true;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              title: const Text('Snarky weather dialogue'),
              subtitle: const Text('Weather with a little attitude.'),
              value: enabled,
              onChanged: (value) async {
                await settings.setDialogueEnabled(value);
              },
              contentPadding: EdgeInsets.zero,
            ),
            if (enabled) ...[
              const SizedBox(height: 4),
              Text(
                'Personality',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: context.metro.foreground,
                ),
              ),
              RadioGroup<Personality>(
                groupValue: prefs.personality,
                onChanged: (value) async {
                  if (value == null) return;
                  await settings.setPersonality(value);
                },
                child: Column(
                  children: [
                    for (final personality in Personality.values)
                      RadioListTile<Personality>(
                        title: Text(personality.label),
                        subtitle: Text(personality.description),
                        value: personality,
                        contentPadding: EdgeInsets.zero,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _PreviewLine(personality: prefs.personality),
            ],
          ],
        );
      },
    );
  }
}

/// A live preview of the chosen personality, using the GPS city's
/// current conditions when there is one, otherwise the first city.
class _PreviewLine extends StatelessWidget {
  const _PreviewLine({required this.personality});

  final Personality personality;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WeatherCubit, WeatherState>(
      builder: (context, state) {
        if (state is! WeatherLoaded || state.cities.isEmpty) {
          return const SizedBox.shrink();
        }
        final data = state.cities.firstWhere(
          (w) => w.city.isCurrentLocation,
          orElse: () => state.cities.first,
        );
        final line = PersonalityDialogue.lineFor(
          weatherCode: data.current.weatherCode,
          temperatureF: data.current.temperature,
          windSpeedMph: data.current.windSpeed,
          personality: personality,
          variant: PersonalityDialogue.dailyVariant(),
        );
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: context.metro.tile),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Preview',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: context.metro.muted,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                line,
                style: TextStyle(
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                  color: context.metro.foreground,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Shown instead of the personality controls for free users: a locked
/// state with an upgrade prompt, never a blank area.
class _LockedPersonalityCard extends StatelessWidget {
  const _LockedPersonalityCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: context.metro.tile),
      child: Column(
        children: [
          Icon(Icons.lock_outline, size: 34, color: context.metro.accent),
          const SizedBox(height: 8),
          Text(
            'Snarky weather dialogue',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: context.metro.foreground,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Premium unlocks weather with personality — snarky, friendly, '
            'or professional.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: context.metro.muted),
          ),
          const SizedBox(height: 12),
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

/// Metro personalization, Windows Phone style: pick an accent color
/// and a dark or light background. Free for everyone — it is the
/// app's look, not a Premium feature.
class _AppearanceSection extends StatelessWidget {
  const _AppearanceSection();

  @override
  Widget build(BuildContext context) {
    final palette = context.metro;
    final settings = context.read<MetroThemeSettings>();
    return ValueListenableBuilder<MetroPrefs>(
      valueListenable: settings.prefs,
      builder: (context, prefs, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'appearance',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w300,
                color: palette.foreground,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Accent color',
              style: TextStyle(fontSize: 16, color: palette.muted),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final accent in MetroAccent.values)
                  GestureDetector(
                    onTap: () => settings.setAccent(accent),
                    child: Container(
                      width: 52,
                      height: 52,
                      color: accent.color,
                      child: prefs.accent == accent
                          ? Icon(Icons.check, color: accent.onColor, size: 28)
                          : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              prefs.accent.label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: palette.foreground,
              ),
            ),
            SwitchListTile(
              title: const Text('Dark background'),
              subtitle: const Text('Off for the light Metro look.'),
              value: prefs.darkBackground,
              onChanged: (value) => settings.setDarkBackground(value),
              contentPadding: EdgeInsets.zero,
            ),
          ],
        );
      },
    );
  }
}
