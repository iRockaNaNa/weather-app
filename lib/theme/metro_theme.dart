import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Metro (Windows Phone) design language for Chance of Bananas.
///
/// Matches the Nanatech website Metro redesign: flat Live Tiles, pivot
/// navigation, big light typography, minimal chrome, and a pickable
/// accent color. Banana yellow is the default accent (black ink on it),
/// cobalt is in the picker like the website. Background is dark by
/// default, light is one tap away in Settings — the same two choices
/// Windows Phone offered.

/// One pickable accent color, Windows Phone style.
enum MetroAccent {
  banana('Banana', Color(0xFFF5C400)),
  cobalt('Cobalt', Color(0xFF0050EF)),
  teal('Teal', Color(0xFF00ABA9)),
  magenta('Magenta', Color(0xFFD80073)),
  lime('Lime', Color(0xFF60A917)),
  orange('Orange', Color(0xFFFA6800)),
  purple('Purple', Color(0xFF6A00FF)),
  crimson('Crimson', Color(0xFFA20025));

  const MetroAccent(this.label, this.color);

  final String label;
  final Color color;

  /// Ink that stays readable on this accent (black on banana, white
  /// on the deeper accents).
  Color get onColor =>
      color.computeLuminance() > 0.35 ? Colors.black : Colors.white;

  static MetroAccent fromStorage(String? name) {
    for (final accent in MetroAccent.values) {
      if (accent.name == name) return accent;
    }
    return MetroAccent.banana;
  }
}

/// The user's Metro choices: accent + dark/light background.
class MetroPrefs {
  const MetroPrefs({
    this.accent = MetroAccent.banana,
    this.darkBackground = true,
  });

  final MetroAccent accent;
  final bool darkBackground;

  MetroPrefs copyWith({MetroAccent? accent, bool? darkBackground}) {
    return MetroPrefs(
      accent: accent ?? this.accent,
      darkBackground: darkBackground ?? this.darkBackground,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is MetroPrefs &&
      other.accent == accent &&
      other.darkBackground == darkBackground;

  @override
  int get hashCode => Object.hash(accent, darkBackground);
}

/// Persists [MetroPrefs] on the device, same pattern as
/// PersonalitySettings. Never throws — defaults stand on any failure.
class MetroThemeSettings {
  static const _accentKey = 'metro_accent';
  static const _darkKey = 'metro_dark_background';

  /// Current choices; the app rebuilds its theme when this changes.
  final ValueNotifier<MetroPrefs> prefs = ValueNotifier(const MetroPrefs());

  bool _loaded = false;

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final sp = await SharedPreferences.getInstance();
      prefs.value = MetroPrefs(
        accent: MetroAccent.fromStorage(sp.getString(_accentKey)),
        darkBackground: sp.getBool(_darkKey) ?? true,
      );
    } catch (_) {
      // Defaults stand: banana accent on dark.
    }
  }

  Future<void> setAccent(MetroAccent accent) async {
    prefs.value = prefs.value.copyWith(accent: accent);
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setString(_accentKey, accent.name);
    } catch (_) {
      // In-memory value still stands for this session.
    }
  }

  Future<void> setDarkBackground(bool dark) async {
    prefs.value = prefs.value.copyWith(darkBackground: dark);
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setBool(_darkKey, dark);
    } catch (_) {
      // In-memory value still stands for this session.
    }
  }

  void dispose() => prefs.dispose();
}

/// The resolved Metro colors for the current theme, carried as a
/// ThemeExtension so every screen reads the same palette.
class MetroPalette extends ThemeExtension<MetroPalette> {
  const MetroPalette({
    required this.accent,
    required this.onAccent,
    required this.background,
    required this.foreground,
    required this.muted,
    required this.tile,
    required this.dark,
  });

  final Color accent;
  final Color onAccent;

  /// Page background: near-black or white, Windows Phone style.
  final Color background;

  /// Primary text on [background].
  final Color foreground;

  /// Secondary text on [background].
  final Color muted;

  /// Neutral tile surface (stats, locked cards, search field).
  final Color tile;

  final bool dark;

  factory MetroPalette.fromPrefs(MetroPrefs prefs) {
    final dark = prefs.darkBackground;
    return MetroPalette(
      accent: prefs.accent.color,
      onAccent: prefs.accent.onColor,
      background: dark ? const Color(0xFF000000) : Colors.white,
      foreground: dark ? Colors.white : Colors.black,
      muted: dark ? const Color(0xFFB3B3B3) : const Color(0xFF595959),
      tile: dark ? const Color(0xFF1F1F1F) : const Color(0xFFF2F2F2),
      dark: dark,
    );
  }

  /// Fallback so widgets still render under a plain MaterialApp
  /// (widget tests, previews): banana on dark, the app default.
  static const fallback = MetroPalette(
    accent: Color(0xFFF5C400),
    onAccent: Colors.black,
    background: Color(0xFF000000),
    foreground: Colors.white,
    muted: Color(0xFFB3B3B3),
    tile: Color(0xFF1F1F1F),
    dark: true,
  );

  @override
  MetroPalette copyWith({
    Color? accent,
    Color? onAccent,
    Color? background,
    Color? foreground,
    Color? muted,
    Color? tile,
    bool? dark,
  }) {
    return MetroPalette(
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      background: background ?? this.background,
      foreground: foreground ?? this.foreground,
      muted: muted ?? this.muted,
      tile: tile ?? this.tile,
      dark: dark ?? this.dark,
    );
  }

  @override
  MetroPalette lerp(ThemeExtension<MetroPalette>? other, double t) {
    if (other is! MetroPalette) return this;
    return MetroPalette(
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      background: Color.lerp(background, other.background, t)!,
      foreground: Color.lerp(foreground, other.foreground, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      tile: Color.lerp(tile, other.tile, t)!,
      dark: t < 0.5 ? dark : other.dark,
    );
  }
}

/// `context.metro` — the current palette, with a safe fallback.
extension MetroContext on BuildContext {
  MetroPalette get metro =>
      Theme.of(this).extension<MetroPalette>() ?? MetroPalette.fallback;
}

/// Builds the app ThemeData from the user's Metro choices: flat,
/// square corners everywhere, light-weight display type, accent
/// buttons. No shadows, no gradients — Metro is flat.
ThemeData metroThemeData(MetroPrefs prefs) {
  final palette = MetroPalette.fromPrefs(prefs);
  final brightness = palette.dark ? Brightness.dark : Brightness.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: palette.accent,
    brightness: brightness,
  ).copyWith(
    primary: palette.accent,
    onPrimary: palette.onAccent,
    surface: palette.background,
    onSurface: palette.foreground,
  );
  const square = RoundedRectangleBorder(borderRadius: BorderRadius.zero);
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: palette.background,
    extensions: [palette],
    appBarTheme: AppBarTheme(
      backgroundColor: palette.background,
      foregroundColor: palette.foreground,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: palette.foreground,
        fontSize: 28,
        fontWeight: FontWeight.w300,
      ),
    ),
    cardTheme: CardThemeData(
      color: palette.tile,
      elevation: 0,
      shape: square,
      margin: EdgeInsets.zero,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: palette.accent,
        foregroundColor: palette.onAccent,
        shape: square,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: palette.dark ? palette.accent : palette.foreground,
        shape: square,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? palette.onAccent
            : palette.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? palette.accent
            : palette.tile,
      ),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? palette.accent
            : palette.muted,
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: palette.accent),
    dividerTheme: DividerThemeData(color: palette.tile, thickness: 1),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: palette.tile,
      contentTextStyle: TextStyle(color: palette.foreground),
      shape: square,
      behavior: SnackBarBehavior.floating,
    ),
    textTheme: TextTheme(
      displayLarge: TextStyle(
        color: palette.foreground,
        fontWeight: FontWeight.w200,
      ),
      headlineLarge: TextStyle(
        color: palette.foreground,
        fontWeight: FontWeight.w300,
      ),
      titleLarge: TextStyle(
        color: palette.foreground,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: TextStyle(color: palette.foreground),
      bodyMedium: TextStyle(color: palette.foreground),
      bodySmall: TextStyle(color: palette.muted),
    ),
  );
}

/// Windows Phone pivot header: big lowercase labels, the selected one
/// in full foreground, the rest muted. Tap to switch. Labels stay
/// large and readable — one clear choice at a time.
class MetroPivot extends StatelessWidget {
  const MetroPivot({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.metro;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Padding(
              padding: EdgeInsets.only(right: i == labels.length - 1 ? 0 : 22),
              child: GestureDetector(
                onTap: () => onSelected(i),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w300,
                      color: i == selectedIndex
                          ? palette.foreground
                          : palette.muted.withValues(alpha: 0.55),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Small all-caps app title, Windows Phone style ("CHANCE OF BANANAS").
class MetroAppTitle extends StatelessWidget {
  const MetroAppTitle({super.key, this.text = 'CHANCE OF BANANAS'});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        letterSpacing: 2.5,
        fontWeight: FontWeight.w600,
        color: context.metro.muted,
      ),
    );
  }
}
