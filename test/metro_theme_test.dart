import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weather_app/theme/metro_theme.dart';

void main() {
  group('MetroAccent', () {
    test('banana is the default accent with black ink', () {
      expect(const MetroPrefs().accent, MetroAccent.banana);
      expect(MetroAccent.banana.color, const Color(0xFFF5C400));
      expect(MetroAccent.banana.onColor, Colors.black);
    });

    test('cobalt is available with white ink', () {
      expect(MetroAccent.cobalt.onColor, Colors.white);
    });

    test('fromStorage round-trips and falls back to banana', () {
      expect(MetroAccent.fromStorage('cobalt'), MetroAccent.cobalt);
      expect(MetroAccent.fromStorage('nope'), MetroAccent.banana);
      expect(MetroAccent.fromStorage(null), MetroAccent.banana);
    });
  });

  group('MetroPalette', () {
    test('dark background is the default', () {
      final palette = MetroPalette.fromPrefs(const MetroPrefs());
      expect(palette.dark, isTrue);
      expect(palette.background, const Color(0xFF000000));
      expect(palette.foreground, Colors.white);
      expect(palette.accent, const Color(0xFFF5C400));
    });

    test('light background flips foreground', () {
      final palette = MetroPalette.fromPrefs(
        const MetroPrefs(darkBackground: false),
      );
      expect(palette.dark, isFalse);
      expect(palette.background, Colors.white);
      expect(palette.foreground, Colors.black);
    });
  });

  testWidgets('MetroPivot shows labels and reports taps', (tester) async {
    var selected = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: metroThemeData(const MetroPrefs()),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return MetroPivot(
                labels: const ['now', 'hourly', '10-day'],
                selectedIndex: selected,
                onSelected: (i) => setState(() => selected = i),
              );
            },
          ),
        ),
      ),
    );
    expect(find.text('now'), findsOneWidget);
    expect(find.text('hourly'), findsOneWidget);
    expect(find.text('10-day'), findsOneWidget);
    await tester.tap(find.text('10-day'));
    await tester.pump();
    expect(selected, 2);
  });
}
