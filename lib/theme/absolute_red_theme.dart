// [Mornye Absolute Red] Identidad visual completa de la app.
// Qué hace: define en UN solo lugar los colores, las tipografías y el tema.
// Para qué: es el equivalente al `:root` de CSS; cambiar un valor acá cambia
// toda la app. Ningún widget de Absolute Red escribe colores o fuentes sueltos.

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mornye/constants/app_info.dart';
import 'package:mornye/providers/custom_font_provider.dart';
import 'package:mornye/providers/theme_provider.dart';
import 'package:mornye/theme/app_theme.dart';
import 'package:mornye/theme/app_tokens.dart';
import 'package:mornye/widgets/absolute_red/terminal_effects.dart';

/// Colores del sistema (basados en /terminal de xB-IOs).
/// El negro predomina, el rojo es el único acento y el hueso es para leer.
abstract final class AbsoluteRedPalette {
  // Base
  static const black = Color(0xFF0A0A0A); // fondo protagonista
  static const red = Color(0xFFE01B1B); // acento: aros, estados, progreso
  static const paper = Color(0xFFDCD8CC); // texto principal (blanco hueso)

  // Texto
  static const paperMuted = Color(0xFF9A968D); // artista, álbum, detalles
  static const lyricPast = Color(0xFF6E6A66); // palabra ya cantada (gris)

  // Superficies (de más hundida a más elevada)
  static const surface1 = Color(0xFF111010);
  static const surface2 = Color(0xFF171414);
  static const surface3 = Color(0xFF1F1A1A);
  static const surface4 = Color(0xFF292222);

  // Rojos derivados
  static const redContainer = Color(0xFF2A0C0C); // fondo de selección
  static const redLine = Color(0xFF7A2A2A); // bordes visibles
  static const redLineSoft = Color(0xFF3A1717); // separadores
  static const redWash = Color(0x24E01B1B); // brillo/pulsación (14 %)
  static const redGlow = Color(0x1AE01B1B); // halo de fondo (10 %)
  static const redGrid = Color(0x0FE01B1B); // cuadrícula (6 %)
  static const redDeep = Color(0xFF8F1111); // rojo sobre superficies claras
  static const error = Color(0xFFFF6B5E); // errores, distinto del acento

  // Efectos de pantalla
  static const scanline = Color(0x1F000000);
  static const grain = Color(0x0DDCD8CC);
  static const vignette = Color(0x59000000);
  static const shadow = Color(0xFF000000);
  static const transparent = Color(0x00000000);
}

/// Tipografías (todas de https://fonts.google.com).
abstract final class AbsoluteRedFonts {
  static const display = 'Orbitron'; // títulos, cifras, botones
  static const mono = 'Cutive Mono'; // etiquetas y metadatos
  // Canciones, fechas, hojas de información y demás textos de lectura.
  static const reading = 'Quantico';
  static const lyrics = 'Geist Pixel'; // letras de las canciones

  /// Eje ELSH de Geist Pixel: el valor 1 es la variante "Square".
  static const lyricsVariations = <FontVariation>[FontVariation('ELSH', 1)];

  /// Inter cubre cirílico y griego, que las otras fuentes no traen.
  static const fallback = <String>[reading, 'Inter'];
}

/// Marca el árbol de widgets que usa Absolute Red. Los componentes originales
/// solo cambian de aspecto cuando este marcador está presente, así los tests
/// y el comportamiento original quedan intactos.
@immutable
class AbsoluteRedTheme extends ThemeExtension<AbsoluteRedTheme> {
  const AbsoluteRedTheme({this.customFont = false});

  /// El usuario eligió su propia fuente o la del sistema: se respeta también
  /// en las letras.
  final bool customFont;

  @override
  AbsoluteRedTheme copyWith() => this;

  @override
  AbsoluteRedTheme lerp(covariant AbsoluteRedTheme? other, double t) => this;
}

/// Ruta del logo xB (solo canal alfa; cada pantalla lo tiñe).
const absoluteRedLogoAsset = 'assets/brand/absolute_red/logo.png';

extension AbsoluteRedContext on BuildContext {
  bool get isAbsoluteRed =>
      Theme.of(this).extension<AbsoluteRedTheme>() != null;

  /// Estilo de las letras de canciones: Geist Pixel "Square" sobre [style].
  /// Sin el tema, o con una fuente elegida por el usuario, no cambia nada.
  TextStyle lyricsStyle(TextStyle style) {
    final theme = Theme.of(this).extension<AbsoluteRedTheme>();
    if (theme == null || theme.customFont) return style;
    return style.copyWith(
      fontFamily: AbsoluteRedFonts.lyrics,
      fontFamilyFallback: AbsoluteRedFonts.fallback,
      fontVariations: AbsoluteRedFonts.lyricsVariations,
      // Geist Pixel trae un solo grosor; así no se "engorda" artificialmente.
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
    );
  }

  /// Nombre visible: el de Absolute Red o, sin el tema, el [original].
  String brandName(String original) =>
      isAbsoluteRed ? AppInfo.displayName : original;

  /// Fuente monoespaciada: Cutive Mono (Google Fonts) o, sin el tema, la del
  /// sistema como en el original.
  String get monoFontFamily =>
      isAbsoluteRed ? AbsoluteRedFonts.mono : 'monospace';

  /// Logo visible en las pantallas que muestran la marca.
  String get brandMarkAsset => isAbsoluteRed
      ? absoluteRedLogoAsset
      : 'assets/images/logo-transparent.png';
}

/// Construye el tema reutilizando [AppTheme] y sobreescribiendo su aspecto.
abstract final class AbsoluteRedThemes {
  static const double radius = 4;
  static const double radiusSmall = 2;
  static const double radiusSheet = 8;

  // Se guarda el último tema para no reconstruirlo en cada rebuild.
  static (TargetPlatform, bool, String?)? _cacheKey;
  static ThemeData? _cache;

  static ThemeData build({bool useSystemFont = false, String? customFamily}) {
    final key = (defaultTargetPlatform, useSystemFont, customFamily);
    final cached = _cache;
    if (cached != null && key == _cacheKey) return cached;
    _cacheKey = key;
    return _cache = _build(
      useSystemFont: useSystemFont,
      customFamily: customFamily,
    );
  }

  static ColorScheme _scheme() =>
      ColorScheme.fromSeed(
        seedColor: AbsoluteRedPalette.red,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AbsoluteRedPalette.red,
        onPrimary: AbsoluteRedPalette.black,
        primaryContainer: AbsoluteRedPalette.redContainer,
        onPrimaryContainer: AbsoluteRedPalette.paper,
        secondary: AbsoluteRedPalette.red,
        onSecondary: AbsoluteRedPalette.black,
        secondaryContainer: AbsoluteRedPalette.redContainer,
        onSecondaryContainer: AbsoluteRedPalette.paper,
        tertiary: AbsoluteRedPalette.paper,
        onTertiary: AbsoluteRedPalette.black,
        tertiaryContainer: AbsoluteRedPalette.surface3,
        onTertiaryContainer: AbsoluteRedPalette.paper,
        error: AbsoluteRedPalette.error,
        onError: AbsoluteRedPalette.black,
        errorContainer: AbsoluteRedPalette.redContainer,
        onErrorContainer: AbsoluteRedPalette.paper,
        surface: AbsoluteRedPalette.black,
        onSurface: AbsoluteRedPalette.paper,
        onSurfaceVariant: AbsoluteRedPalette.paperMuted,
        surfaceDim: AbsoluteRedPalette.black,
        surfaceBright: AbsoluteRedPalette.surface4,
        surfaceContainerLowest: AbsoluteRedPalette.black,
        surfaceContainerLow: AbsoluteRedPalette.surface1,
        surfaceContainer: AbsoluteRedPalette.surface1,
        surfaceContainerHigh: AbsoluteRedPalette.surface2,
        surfaceContainerHighest: AbsoluteRedPalette.surface3,
        outline: AbsoluteRedPalette.redLine,
        outlineVariant: AbsoluteRedPalette.redLineSoft,
        inverseSurface: AbsoluteRedPalette.paper,
        onInverseSurface: AbsoluteRedPalette.black,
        inversePrimary: AbsoluteRedPalette.redDeep,
        shadow: AbsoluteRedPalette.shadow,
        scrim: AbsoluteRedPalette.shadow,
        surfaceTint: AbsoluteRedPalette.transparent,
      );

  /// Orbitron para jerarquía, Cutive Mono para datos, Quantico (o la fuente
  /// que el usuario haya elegido) para canciones y textos de lectura.
  static TextTheme _textTheme(TextTheme base, String? reading, bool custom) {
    TextStyle? display(TextStyle? style, {double spacing = 0.8}) =>
        style?.copyWith(
          fontFamily: AbsoluteRedFonts.display,
          fontFamilyFallback: AbsoluteRedFonts.fallback,
          letterSpacing: spacing,
          fontWeight: FontWeight.w600,
        );
    // Con fuente propia o del sistema, la lectura respeta la elección.
    TextStyle? mono(TextStyle? style, {double spacing = 0.2}) => custom
        ? style
        : style?.copyWith(
            fontFamily: AbsoluteRedFonts.mono,
            fontFamilyFallback: AbsoluteRedFonts.fallback,
            letterSpacing: spacing,
          );
    TextStyle? read(TextStyle? style) => style?.copyWith(
      fontFamily: reading,
      // Respaldo para alfabetos que Quantico no trae.
      fontFamilyFallback: custom ? null : AbsoluteRedFonts.fallback,
      letterSpacing: 0,
    );

    return base.copyWith(
      displayLarge: display(base.displayLarge),
      displayMedium: display(base.displayMedium),
      displaySmall: display(base.displaySmall),
      headlineLarge: display(base.headlineLarge),
      headlineMedium: display(base.headlineMedium),
      headlineSmall: display(base.headlineSmall, spacing: 0.4),
      titleLarge: display(base.titleLarge, spacing: 0.6),
      titleMedium: read(base.titleMedium),
      titleSmall: read(base.titleSmall),
      bodyLarge: read(base.bodyLarge),
      bodyMedium: mono(base.bodyMedium),
      bodySmall: mono(
        base.bodySmall,
      )?.copyWith(color: AbsoluteRedPalette.paperMuted),
      labelLarge: display(base.labelLarge, spacing: 1),
      labelMedium: mono(base.labelMedium, spacing: 0.6),
      labelSmall: mono(base.labelSmall, spacing: 0.8),
    );
  }

  static ThemeData _build({
    required bool useSystemFont,
    required String? customFamily,
  }) {
    final custom = useSystemFont || customFamily != null;
    final reading =
        customFamily ?? (useSystemFont ? null : AbsoluteRedFonts.reading);
    final scheme = _scheme();
    final base = AppTheme.dark(
      dynamicScheme: scheme,
      isAmoled: true,
      useSystemFont: useSystemFont,
      fontFamily: reading,
    );
    final text = _textTheme(base.textTheme, reading, custom);
    final tokens =
        (base.extension<AppTokens>() ?? AppTokens.standard).copyWith(
          radiusBadge: radiusSmall,
          radiusThumb: radiusSmall,
          radiusCover: radiusSmall,
          radiusControl: radius,
          radiusCard: radius,
          radiusSheet: radiusSheet,
        );

    final corner = BorderRadius.circular(radius);
    const lineRed = BorderSide(color: AbsoluteRedPalette.red);
    const lineDim = BorderSide(color: AbsoluteRedPalette.redLine);
    const lineSoft = BorderSide(color: AbsoluteRedPalette.redLineSoft);
    final shape = RoundedRectangleBorder(borderRadius: corner);
    final shapeRed = RoundedRectangleBorder(
      borderRadius: corner,
      side: lineRed,
    );
    final shapeDim = RoundedRectangleBorder(
      borderRadius: corner,
      side: lineDim,
    );
    const displayLabel = TextStyle(
      fontFamily: AbsoluteRedFonts.display,
      fontFamilyFallback: AbsoluteRedFonts.fallback,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 1,
    );
    const monoLabel = TextStyle(
      fontFamily: AbsoluteRedFonts.mono,
      fontFamilyFallback: AbsoluteRedFonts.fallback,
      fontSize: 11,
      letterSpacing: 0.6,
    );
    Color selected(Set<WidgetState> states, Color on, Color off) =>
        states.contains(WidgetState.selected) ? on : off;
    // Botón estándar: fondo negro, aro y texto rojos (nunca bloque relleno).
    final buttonStyle = FilledButton.styleFrom(
      backgroundColor: AbsoluteRedPalette.black,
      foregroundColor: AbsoluteRedPalette.red,
      side: lineRed,
      shape: shape,
      textStyle: displayLabel,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    );

    return base.copyWith(
      scaffoldBackgroundColor: AbsoluteRedPalette.black,
      canvasColor: AbsoluteRedPalette.black,
      splashColor: AbsoluteRedPalette.redWash,
      highlightColor: AbsoluteRedPalette.redWash,
      textTheme: text,
      primaryTextTheme: text,
      iconTheme: const IconThemeData(color: AbsoluteRedPalette.paper),
      extensions: <ThemeExtension<dynamic>>[
        tokens,
        AbsoluteRedTheme(customFont: custom),
      ],
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: AbsoluteRedPalette.black,
        foregroundColor: AbsoluteRedPalette.paper,
        surfaceTintColor: AbsoluteRedPalette.transparent,
        scrolledUnderElevation: 0,
        titleTextStyle: displayLabel.copyWith(
          color: AbsoluteRedPalette.paper,
          fontSize: 17,
          letterSpacing: 1.4,
        ),
      ),
      navigationBarTheme: base.navigationBarTheme.copyWith(
        backgroundColor: AbsoluteRedPalette.black,
        surfaceTintColor: AbsoluteRedPalette.transparent,
        indicatorColor: AbsoluteRedPalette.redWash,
        indicatorShape: shapeRed,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: selected(
              states,
              AbsoluteRedPalette.red,
              AbsoluteRedPalette.paperMuted,
            ),
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => monoLabel.copyWith(
            color: selected(
              states,
              AbsoluteRedPalette.red,
              AbsoluteRedPalette.paperMuted,
            ),
          ),
        ),
      ),
      navigationRailTheme: base.navigationRailTheme.copyWith(
        backgroundColor: AbsoluteRedPalette.black,
        indicatorColor: AbsoluteRedPalette.redWash,
        indicatorShape: shapeRed,
        selectedIconTheme: const IconThemeData(color: AbsoluteRedPalette.red),
        unselectedIconTheme: const IconThemeData(
          color: AbsoluteRedPalette.paperMuted,
        ),
        selectedLabelTextStyle: monoLabel.copyWith(
          color: AbsoluteRedPalette.red,
        ),
        unselectedLabelTextStyle: monoLabel.copyWith(
          color: AbsoluteRedPalette.paperMuted,
        ),
      ),
      cardTheme: base.cardTheme.copyWith(
        color: AbsoluteRedPalette.surface1,
        surfaceTintColor: AbsoluteRedPalette.transparent,
        shape: RoundedRectangleBorder(borderRadius: corner, side: lineSoft),
      ),
      filledButtonTheme: FilledButtonThemeData(style: buttonStyle),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AbsoluteRedPalette.black,
          foregroundColor: AbsoluteRedPalette.red,
          side: lineRed,
          shape: shape,
          textStyle: displayLabel,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AbsoluteRedPalette.paper,
          side: lineDim,
          shape: shape,
          textStyle: displayLabel,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AbsoluteRedPalette.red,
          shape: shape,
          textStyle: displayLabel,
        ),
      ),
      floatingActionButtonTheme: base.floatingActionButtonTheme.copyWith(
        backgroundColor: AbsoluteRedPalette.black,
        foregroundColor: AbsoluteRedPalette.red,
        elevation: 0,
        shape: shapeRed,
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: AbsoluteRedPalette.surface1,
        border: OutlineInputBorder(borderRadius: corner, borderSide: lineSoft),
        enabledBorder: OutlineInputBorder(
          borderRadius: corner,
          borderSide: lineSoft,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: corner,
          borderSide: lineRed,
        ),
      ),
      listTileTheme: base.listTileTheme.copyWith(
        shape: shape,
        iconColor: AbsoluteRedPalette.paperMuted,
        selectedColor: AbsoluteRedPalette.red,
        selectedTileColor: AbsoluteRedPalette.redWash,
      ),
      dialogTheme: base.dialogTheme.copyWith(
        backgroundColor: AbsoluteRedPalette.surface1,
        surfaceTintColor: AbsoluteRedPalette.transparent,
        elevation: 0,
        shape: shapeDim,
      ),
      bottomSheetTheme: base.bottomSheetTheme.copyWith(
        backgroundColor: AbsoluteRedPalette.surface1,
        modalBackgroundColor: AbsoluteRedPalette.surface1,
        surfaceTintColor: AbsoluteRedPalette.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(radiusSheet),
          ),
          side: lineDim,
        ),
      ),
      snackBarTheme: base.snackBarTheme.copyWith(
        backgroundColor: AbsoluteRedPalette.surface2,
        actionTextColor: AbsoluteRedPalette.red,
        contentTextStyle: TextStyle(
          color: AbsoluteRedPalette.paper,
          fontFamily: reading,
        ),
        shape: shapeRed,
      ),
      progressIndicatorTheme: base.progressIndicatorTheme.copyWith(
        color: AbsoluteRedPalette.red,
        linearTrackColor: AbsoluteRedPalette.redLineSoft,
        circularTrackColor: AbsoluteRedPalette.redLineSoft,
      ),
      // [Mornye Absolute Red] Barra B "regla" para todos los deslizadores; el
      // progreso de la canción la reemplaza por la barra A "bloques".
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: AbsoluteRedPalette.red,
        inactiveTrackColor: AbsoluteRedPalette.redLineSoft,
        thumbColor: AbsoluteRedPalette.red,
        overlayColor: AbsoluteRedPalette.redWash,
        trackHeight: 4,
        trackShape: const TerminalRulerTrackShape(),
        thumbShape: const TerminalRulerThumbShape(),
        tickMarkShape: SliderTickMarkShape.noTickMark,
        valueIndicatorColor: AbsoluteRedPalette.surface3,
        valueIndicatorTextStyle: const TextStyle(
          color: AbsoluteRedPalette.paper,
          fontFamily: AbsoluteRedFonts.mono,
          fontFamilyFallback: AbsoluteRedFonts.fallback,
          fontSize: 12,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => selected(
            states,
            AbsoluteRedPalette.red,
            AbsoluteRedPalette.paperMuted,
          ),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => selected(
            states,
            AbsoluteRedPalette.redContainer,
            AbsoluteRedPalette.black,
          ),
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => selected(
            states,
            AbsoluteRedPalette.red,
            AbsoluteRedPalette.redLine,
          ),
        ),
      ),
      // [Mornye Absolute Red] Chip elegido: aro rojo vivo de 1,8 dp y texto
      // rojo; sin elegir, borde apagado y texto gris.
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: AbsoluteRedPalette.black,
        selectedColor: AbsoluteRedPalette.redContainer,
        side: WidgetStateBorderSide.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? const BorderSide(color: AbsoluteRedPalette.red, width: 1.8)
              : lineSoft,
        ),
        shape: shape,
        checkmarkColor: AbsoluteRedPalette.red,
        labelStyle: monoLabel.copyWith(
          fontSize: 13,
          color: WidgetStateColor.resolveWith(
            (states) => selected(
              states,
              AbsoluteRedPalette.red,
              AbsoluteRedPalette.paper,
            ),
          ),
        ),
      ),
      // [Mornye Absolute Red] Selector por segmentos: el elegido en rojo.
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => selected(
              states,
              AbsoluteRedPalette.redContainer,
              AbsoluteRedPalette.black,
            ),
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => selected(
              states,
              AbsoluteRedPalette.red,
              AbsoluteRedPalette.paperMuted,
            ),
          ),
          side: const WidgetStatePropertyAll(lineDim),
          shape: WidgetStatePropertyAll(shape),
        ),
      ),
      // [Mornye Absolute Red] Botones de icono que quedan marcados: aro rojo.
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          side: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? const BorderSide(color: AbsoluteRedPalette.red, width: 1.5)
                : null,
          ),
        ),
      ),
      popupMenuTheme: base.popupMenuTheme.copyWith(
        color: AbsoluteRedPalette.surface1,
        shape: shapeDim,
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: const WidgetStatePropertyAll(
            AbsoluteRedPalette.surface1,
          ),
          surfaceTintColor: const WidgetStatePropertyAll(
            AbsoluteRedPalette.transparent,
          ),
          padding: const WidgetStatePropertyAll(EdgeInsets.all(4)),
          shape: WidgetStatePropertyAll(shapeDim),
        ),
      ),
      tabBarTheme: base.tabBarTheme.copyWith(
        labelColor: AbsoluteRedPalette.red,
        unselectedLabelColor: AbsoluteRedPalette.paperMuted,
        dividerColor: AbsoluteRedPalette.redLineSoft,
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(color: AbsoluteRedPalette.red, width: 2),
        ),
        labelStyle: displayLabel,
        unselectedLabelStyle: displayLabel,
      ),
      dividerTheme: base.dividerTheme.copyWith(
        color: AbsoluteRedPalette.redLineSoft,
      ),
    );
  }
}

/// Reemplaza a `DynamicColorWrapper` en la app: un único estilo, siempre
/// oscuro. Los ajustes de estilo/color guardados no se borran, no se aplican.
class AbsoluteRedThemeBuilder extends ConsumerWidget {
  const AbsoluteRedThemeBuilder({super.key, required this.builder});

  final Widget Function(ThemeData light, ThemeData dark, ThemeMode mode)
  builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Las preferencias de fuente del usuario se siguen respetando.
    final useSystemFont = ref.watch(
      themeProvider.select((s) => s.useSystemFont),
    );
    final customFamily = ref.watch(
      customFontFamilyProvider.select((font) => font.asData?.value),
    );
    final theme = AbsoluteRedThemes.build(
      useSystemFont: useSystemFont,
      customFamily: customFamily,
    );
    return builder(theme, theme, ThemeMode.dark);
  }
}
