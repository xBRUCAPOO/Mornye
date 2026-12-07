// [Mornye Absolute Red] Pruebas del modelo de temas (xB, Mely, Personalizado).
// Qué hace: comprueba los valores de fábrica de cada tema, que las opciones se
// guarden por tema, la clave de caché, la lectura/escritura y que el azul de
// Mely se lea sobre el fondo casi negro.
// Para qué: que un cambio en las opciones no rompa el tema de otro sin avisar.

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mornye/theme/absolute_red_theme.dart';
import 'package:mornye/theme/ar_theme_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('valores de fábrica', () {
    test('xB conserva la terminal', () {
      const xb = ArThemeSettings();
      expect(xb.id, ArThemeId.xb);
      expect(xb.option(ArOption.squareButtons), isTrue);
      expect(xb.option(ArOption.screenEffects), isTrue);
      expect(xb.option(ArOption.bootSplash), isTrue);
      expect(xb.option(ArOption.softAnimations), isFalse);
      expect(xb.option(ArOption.lightMode), isFalse);
    });

    test('Mely quita los efectos de terminal y calma las animaciones', () {
      const mely = ArThemeSettings(id: ArThemeId.mely);
      expect(mely.option(ArOption.screenEffects), isFalse);
      expect(mely.option(ArOption.bootSplash), isFalse);
      expect(mely.option(ArOption.softAnimations), isTrue);
      expect(mely.option(ArOption.themeFonts), isTrue);
    });
  });

  group('opciones por tema', () {
    test('cambiar una opción no toca a los otros temas', () {
      final changed = const ArThemeSettings().withOption(
        ArOption.squareButtons,
        false,
      );
      expect(changed.option(ArOption.squareButtons), isFalse);
      expect(
        changed.option(ArOption.squareButtons, forTheme: ArThemeId.custom),
        arOptionDefault(ArThemeId.custom, ArOption.squareButtons),
      );
    });

    test('restablecer vuelve a los valores de fábrica solo de ese tema', () {
      final changed = const ArThemeSettings(id: ArThemeId.mely)
          .withOption(ArOption.lightMode, true)
          .withOption(ArOption.lightMode, true, forTheme: ArThemeId.xb);
      final reset = changed.withoutOptions(ArThemeId.mely);
      expect(reset.option(ArOption.lightMode), isFalse);
      expect(reset.option(ArOption.lightMode, forTheme: ArThemeId.xb), isTrue);
    });

    test('la clave de caché cambia con las opciones y el color', () {
      const custom = ArThemeSettings(id: ArThemeId.custom);
      final other = custom.withOption(ArOption.pureBlack, true);
      expect(other.cacheKey, isNot(custom.cacheKey));
      expect(
        custom.copyWith(customAccent: 0xFF2E7DFF).cacheKey,
        isNot(custom.cacheKey),
      );
      // En Mely el color del tema Personalizado no importa.
      const mely = ArThemeSettings(id: ArThemeId.mely);
      expect(mely.copyWith(customAccent: 0xFF2E7DFF).cacheKey, mely.cacheKey);
    });
  });

  group('guardado', () {
    test('lee y escribe la elección', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      expect(loadArThemeSettings(prefs), const ArThemeSettings());

      final next = const ArThemeSettings(
        id: ArThemeId.custom,
        customAccent: 0xFF12B5CB,
      ).withOption(ArOption.pureBlack, true);
      await saveArThemeSettings(prefs, next, null);
      expect(loadArThemeSettings(prefs), next);
    });

    test('datos dañados dan los valores de fábrica', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        kArThemeKey: 'no-existe',
        kArOptionsKey: '{esto no es json',
      });
      final prefs = await SharedPreferences.getInstance();
      expect(loadArThemeSettings(prefs), const ArThemeSettings());
    });
  });

  group('colores', () {
    test('Mely: fondo casi negro y azul legible como texto', () {
      final colors = ArColors.fromAccent(ArColors.melyAccent);
      expect(colors.accent, ArColors.melyAccent);
      expect(colors.background.computeLuminance(), lessThan(0.01));
      // El #020181 relleno no se lee como texto; la tinta clara sí.
      expect(_contrast(colors.accentText, colors.background), greaterThan(4));
      expect(_contrast(colors.text, colors.background), greaterThan(10));
    });

    test('el fondo negro puro es #000000', () {
      final colors = ArColors.fromAccent(
        ArColors.melyAccent,
        pureBlack: true,
      );
      expect(colors.background.toARGB32(), 0xFF000000);
    });

    test('Personalizado: cualquier color deja fondo casi negro y texto claro', () {
      for (final preset in kArAccentPresets) {
        final colors = ArColors.fromAccent(Color(preset));
        expect(colors.background.computeLuminance(), lessThan(0.02));
        expect(_contrast(colors.text, colors.background), greaterThan(10));
        expect(
          _contrast(colors.accentText, colors.background),
          greaterThan(4),
          reason: 'color 0x${preset.toRadixString(16)}',
        );
      }
    });
  });

  // [Mornye Absolute Red] Colores que se mandan a los widgets del escritorio.
  group('colores de los widgets', () {
    test('xB manda los mismos colores que colors.xml', () {
      // Así un widget en xB se ve igual antes y después de abrir la app.
      expect(ArColors.xb.toWidgetColors(), {
        'background': 0xFF0A0A0A, // arBlack
        'surface': 0xFF171414, // arSurface
        'text': 0xFFDCD8CC, // arPaper
        'textMuted': 0xFF9A968D, // arPaperMuted
        'accent': 0xFFE01B1B, // arRed
        'line': 0xFF7A2A2A, // arRedLine
        'lineSoft': 0xFF3A1717, // arRedContainer
      });
    });

    test('Mely usa el azul legible como acento', () {
      final mely = ArColors.fromAccent(ArColors.melyAccent);
      expect(
        mely.toWidgetColors()['accent'],
        mely.accentText.toARGB32(),
      );
    });
  });
}
