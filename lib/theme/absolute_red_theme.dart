// [Mornye Absolute Red] Identidad visual completa de la app.
// Qué hace: define en UN solo lugar los colores, las tipografías y el tema.
// Para qué: es el equivalente al `:root` de CSS; cambiar un valor acá cambia
// toda la app. Ningún widget de Absolute Red escribe colores o fuentes sueltos.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mornye/constants/app_info.dart';
import 'package:mornye/providers/ar_theme_provider.dart';
import 'package:mornye/providers/custom_font_provider.dart';
import 'package:mornye/providers/theme_provider.dart';
import 'package:mornye/services/player_widget_service.dart';
import 'package:mornye/theme/ar_theme_settings.dart';
import 'package:mornye/theme/app_theme.dart';
import 'package:mornye/theme/page_transitions.dart';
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

/// [Mely / Personalizado] Colores completos de un tema. Cada tema es un
/// conjunto de estos valores; los widgets nunca escriben colores sueltos.
/// - [accent]: color de relleno (botones, selección, indicadores).
/// - [accentText]: la misma tinta pero legible sobre fondo oscuro (texto,
///   íconos y barras activas). En xB es el mismo rojo.
@immutable
class ArColors {
  const ArColors({
    required this.background,
    required this.surface1,
    required this.surface2,
    required this.surface3,
    required this.surface4,
    required this.text,
    required this.textMuted,
    required this.lyricPast,
    required this.accent,
    required this.onAccent,
    required this.accentText,
    required this.accentContainer,
    required this.line,
    required this.lineSoft,
    required this.wash,
    required this.glow,
    required this.grid,
    required this.deep,
    required this.error,
    required this.errorContainer,
  });

  final Color background;
  final Color surface1;
  final Color surface2;
  final Color surface3;
  final Color surface4;
  final Color text;
  final Color textMuted;
  final Color lyricPast;
  final Color accent;
  final Color onAccent;
  final Color accentText;
  final Color accentContainer;
  final Color line;
  final Color lineSoft;
  final Color wash;
  final Color glow;
  final Color grid;
  final Color deep;
  final Color error;
  final Color errorContainer;

  /// Azul principal del tema Mely.
  static const melyAccent = Color(0xFF020181);

  /// Rojo de error de los temas Mely y Personalizado (sobre fondo oscuro).
  static const _softError = Color(0xFFFF6B5E);
  static const _softErrorContainer = Color(0xFF3A1511);

  /// Tema xB: la paleta de la terminal (negro, rojo y hueso).
  static const xb = ArColors(
    background: AbsoluteRedPalette.black,
    surface1: AbsoluteRedPalette.surface1,
    surface2: AbsoluteRedPalette.surface2,
    surface3: AbsoluteRedPalette.surface3,
    surface4: AbsoluteRedPalette.surface4,
    text: AbsoluteRedPalette.paper,
    textMuted: AbsoluteRedPalette.paperMuted,
    lyricPast: AbsoluteRedPalette.lyricPast,
    accent: AbsoluteRedPalette.red,
    onAccent: AbsoluteRedPalette.black,
    accentText: AbsoluteRedPalette.red,
    accentContainer: AbsoluteRedPalette.redContainer,
    line: AbsoluteRedPalette.redLine,
    lineSoft: AbsoluteRedPalette.redLineSoft,
    wash: AbsoluteRedPalette.redWash,
    glow: AbsoluteRedPalette.redGlow,
    grid: AbsoluteRedPalette.redGrid,
    deep: AbsoluteRedPalette.redDeep,
    error: AbsoluteRedPalette.error,
    errorContainer: AbsoluteRedPalette.redContainer,
  );

  static Color _hsl(double hue, double saturation, double lightness) =>
      HSLColor.fromAHSL(
        1,
        hue,
        saturation.clamp(0.0, 1.0),
        lightness.clamp(0.0, 1.0),
      ).toColor();

  /// Genera un tema oscuro a partir de un color: fondos casi negros con un
  /// velo del color, texto claro con un matiz del color y el color como
  /// acento. Con [pureBlack] el fondo es negro puro.
  factory ArColors.fromAccent(Color accent, {bool pureBlack = false}) {
    final hsl = HSLColor.fromColor(accent);
    final hue = hsl.hue;
    final sat = hsl.saturation;
    // Un color sin matiz (gris, blanco) da fondos neutros.
    final tint = (sat * 0.55).clamp(0.0, 0.6);
    Color bg(double lightness) => _hsl(hue, tint, lightness);
    final text = _hsl(hue, (sat * 0.25).clamp(0.0, 0.3), 0.92);
    // Sobre fondo casi negro, un color oscuro (como #020181) no se lee: el
    // texto y los íconos usan una versión más clara de la misma tinta.
    final accentText = hsl.lightness >= 0.62 ? accent : _hsl(hue, sat, 0.72);
    return ArColors(
      background: pureBlack ? bg(0) : bg(0.028),
      surface1: bg(pureBlack ? 0.02 : 0.045),
      surface2: bg(pureBlack ? 0.045 : 0.068),
      surface3: bg(pureBlack ? 0.075 : 0.098),
      surface4: bg(pureBlack ? 0.11 : 0.135),
      text: text,
      textMuted: _hsl(hue, (sat * 0.2).clamp(0.0, 0.25), 0.66),
      lyricPast: _hsl(hue, (sat * 0.15).clamp(0.0, 0.2), 0.40),
      accent: accent,
      onAccent: accent.computeLuminance() > 0.4 ? bg(0.03) : text,
      accentText: accentText,
      accentContainer: hsl.lightness <= 0.35
          ? accent
          : _hsl(hue, sat * 0.9, 0.30),
      line: _hsl(hue, sat * 0.55, 0.30),
      lineSoft: _hsl(hue, sat * 0.5, 0.15),
      wash: accentText.withValues(alpha: 0.14),
      glow: accentText.withValues(alpha: 0.10),
      grid: accentText.withValues(alpha: 0.06),
      deep: _hsl(hue, sat, 0.30),
      error: _softError,
      errorContainer: _softErrorContainer,
    );
  }

  /// [Mornye Absolute Red] Colores para los widgets del escritorio de Android
  /// (ver ArWidgetTheme.kt), como enteros ARGB. El acento es [accentText]:
  /// los widgets son oscuros y el aro o el texto tienen que leerse.
  Map<String, int> toWidgetColors() => <String, int>{
    'background': background.toARGB32(),
    'surface': surface2.toARGB32(),
    'text': text.toARGB32(),
    'textMuted': textMuted.toARGB32(),
    'accent': accentText.toARGB32(),
    'line': line.toARGB32(),
    'lineSoft': lineSoft.toARGB32(),
  };

  /// Colores del tema elegido.
  static ArColors forSettings(ArThemeSettings settings) {
    final pure = settings.option(ArOption.pureBlack);
    switch (settings.id) {
      case ArThemeId.xb:
        return xb;
      case ArThemeId.mely:
        return ArColors.fromAccent(melyAccent, pureBlack: pure);
      case ArThemeId.custom:
        return ArColors.fromAccent(
          Color(settings.customAccent),
          pureBlack: pure,
        );
    }
  }
}

/// Tipografías (todas de https://fonts.google.com).
abstract final class AbsoluteRedFonts {
  // [Mely] Títulos, texto y letras.
  // [Mornye Absolute Red] Barlow (títulos), Fredoka (texto) y Caveat (letras):
  // reemplazan a Bilbo Swash Caps, Nothing You Could Do y Playwrite ID, que
  // costaban leer en textos largos.
  static const melyTitle = 'Barlow';
  static const melyText = 'Fredoka';
  static const melyLyrics = 'Caveat';
  // [Personalizado] Títulos, texto y letras.
  static const customTitle = 'Dosis';
  static const customText = 'Space Grotesk';
  static const customLyrics = 'Alexandria';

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

/// Marca el árbol de widgets que usa Absolute Red y lleva lo propio del tema
/// elegido (colores, opciones y tipografía de las letras). Los componentes
/// originales solo cambian de aspecto cuando este marcador está presente, así
/// los tests y el comportamiento original quedan intactos.
@immutable
class AbsoluteRedTheme extends ThemeExtension<AbsoluteRedTheme> {
  const AbsoluteRedTheme({
    this.customFont = false,
    this.id = ArThemeId.xb,
    this.colors = ArColors.xb,
    this.options = const <ArOption>{},
    this.lyricsFamily = AbsoluteRedFonts.lyrics,
    this.lyricsVariations = AbsoluteRedFonts.lyricsVariations,
    this.lyricsWeight = FontWeight.w400,
    this.lyricsHeight,
  });

  /// El usuario eligió su propia fuente o la del sistema: se respeta también
  /// en las letras.
  final bool customFont;

  /// Tema elegido.
  final ArThemeId id;

  /// Colores del tema elegido.
  final ArColors colors;

  /// Opciones activas (ya resueltas con los valores de fábrica del tema).
  final Set<ArOption> options;

  /// Tipografía de las letras de canciones y sus ajustes.
  final String lyricsFamily;
  final List<FontVariation>? lyricsVariations;

  /// Grosor fijo de las letras; null respeta el que pida cada pantalla.
  final FontWeight? lyricsWeight;

  /// Altura de línea de las letras; null respeta la de cada pantalla.
  final double? lyricsHeight;

  /// Estilo "terminal" (solo el tema xB): bordes con aro, brillo, bloques.
  bool get terminal => id == ArThemeId.xb;

  bool option(ArOption option) => options.contains(option);

  @override
  AbsoluteRedTheme copyWith() => this;

  @override
  AbsoluteRedTheme lerp(covariant AbsoluteRedTheme? other, double t) => this;
}

/// Ruta del logo xB (solo canal alfa; cada pantalla lo tiñe).
const absoluteRedLogoAsset = 'assets/brand/absolute_red/logo.png';

extension AbsoluteRedContext on BuildContext {
  AbsoluteRedTheme? get _arTheme => Theme.of(this).extension<AbsoluteRedTheme>();

  /// Estilo terminal (solo el tema xB). Con Mely, Personalizado o sin el
  /// tema, los componentes son los originales de Mornye.
  bool get isAbsoluteRed => _arTheme?.terminal ?? false;

  /// Hay un tema de Absolute Red activo (cualquiera de los tres).
  bool get isArThemed => _arTheme != null;

  /// Colores del tema activo (xB si no hay ninguno).
  ArColors get arColors => _arTheme?.colors ?? ArColors.xb;

  /// Si la opción [option] está activa en el tema actual.
  bool arOption(ArOption option) => _arTheme?.option(option) ?? false;

  /// Estilo de las letras de canciones con la tipografía del tema sobre
  /// [style]. Sin el tema, con una fuente elegida por el usuario o con la
  /// opción apagada, no cambia nada.
  TextStyle lyricsStyle(TextStyle style) {
    final theme = _arTheme;
    if (theme == null ||
        theme.customFont ||
        !theme.option(ArOption.lyricsThemeFont)) {
      return style;
    }
    return style.copyWith(
      fontFamily: theme.lyricsFamily,
      fontFamilyFallback: AbsoluteRedFonts.fallback,
      fontVariations: theme.lyricsVariations,
      // Algunas fuentes traen un solo grosor; así no se "engordan" de forma
      // artificial.
      fontWeight: theme.lyricsWeight ?? style.fontWeight,
      letterSpacing: 0,
      height: theme.lyricsHeight ?? style.height,
    );
  }

  /// Nombre visible: el de Absolute Red o, sin el tema, el [original].
  String brandName(String original) =>
      isArThemed ? AppInfo.displayName : original;

  /// Fuente monoespaciada: Cutive Mono (Google Fonts) en xB o, sin el tema,
  /// la del sistema como en el original.
  String get monoFontFamily =>
      isAbsoluteRed ? AbsoluteRedFonts.mono : 'monospace';

  /// Logo visible en las pantallas que muestran la marca.
  String get brandMarkAsset =>
      isArThemed ? absoluteRedLogoAsset : 'assets/images/logo-transparent.png';
}

/// [Mely] Transición tranquila: la pantalla aparece con un fundido y sube un
/// poco. Solo usa opacidad y desplazamiento (baratos incluso en móviles
/// viejos); no escala ni desenfoca.
class ArCalmPageTransitionsBuilder extends PageTransitionsBuilder {
  const ArCalmPageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 380);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 300);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final eased = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: eased,
      child: SlideTransition(
        position: eased.drive(
          Tween<Offset>(begin: const Offset(0, 0.02), end: Offset.zero),
        ),
        child: child,
      ),
    );
  }
}

/// [Modo ligero] Cambio de pantalla sin animación.
class ArInstantPageTransitionsBuilder extends PageTransitionsBuilder {
  const ArInstantPageTransitionsBuilder();

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Duration get reverseTransitionDuration => Duration.zero;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}

/// Construye el tema reutilizando [AppTheme] y sobreescribiendo su aspecto.
abstract final class AbsoluteRedThemes {
  static const double radius = 4;
  static const double radiusSmall = 2;
  static const double radiusSheet = 8;

  // Se guarda el último tema para no reconstruirlo en cada rebuild.
  static (TargetPlatform, bool, String?, String)? _cacheKey;
  static ThemeData? _cache;

  /// Construye el tema elegido en [ar] (xB, Mely o Personalizado).
  static ThemeData build({
    bool useSystemFont = false,
    String? customFamily,
    ArThemeSettings ar = const ArThemeSettings(),
  }) {
    final key = (defaultTargetPlatform, useSystemFont, customFamily, ar.cacheKey);
    final cached = _cache;
    if (cached != null && key == _cacheKey) return cached;
    _cacheKey = key;
    final theme = ar.id == ArThemeId.xb
        ? _build(
            useSystemFont: useSystemFont,
            customFamily: customFamily,
            options: ar.activeOptions,
          )
        : _buildSoft(
            ar: ar,
            useSystemFont: useSystemFont,
            customFamily: customFamily,
          );
    return _cache = _applyCommonOptions(theme, ar.activeOptions);
  }

  /// Opciones que valen para los tres temas: modo ligero (sin ondas ni
  /// transiciones) y transiciones tranquilas.
  static ThemeData _applyCommonOptions(
    ThemeData theme,
    Set<ArOption> options,
  ) {
    final light = options.contains(ArOption.lightMode);
    final calm = options.contains(ArOption.softAnimations);
    if (!light && !calm) return theme;
    const instant = ArInstantPageTransitionsBuilder();
    const smooth = ReducedMotionPageTransitionsBuilder(
      ArCalmPageTransitionsBuilder(),
    );
    final PageTransitionsBuilder builder = light ? instant : smooth;
    return theme.copyWith(
      // Sin ondas animadas en modo ligero; con animaciones suaves, la onda
      // clásica (más liviana que el destello de Material 3).
      splashFactory: light ? NoSplash.splashFactory : InkRipple.splashFactory,
      pageTransitionsTheme: PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          for (final platform in TargetPlatform.values) platform: builder,
        },
      ),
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
    Set<ArOption> options = const <ArOption>{},
  }) {
    final custom = useSystemFont || customFamily != null;
    // [Opción "botones cuadrados"] Apagada, las formas del tema se redondean.
    final square = options.contains(ArOption.squareButtons);
    final radius = square ? AbsoluteRedThemes.radius : 14.0;
    final radiusSmall = square ? AbsoluteRedThemes.radiusSmall : 8.0;
    final radiusSheet = square ? AbsoluteRedThemes.radiusSheet : 24.0;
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
        AbsoluteRedTheme(
          customFont: custom,
          id: ArThemeId.xb,
          colors: ArColors.xb,
          options: options,
        ),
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
        // [Botones cuadrados] El radio depende de la opción: ya no es const.
        shape: RoundedRectangleBorder(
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

  /// [Mely / Personalizado] Esquema de colores oscuro del tema. Los roles
  /// "primary" llevan la tinta legible sobre fondo oscuro (texto, íconos,
  /// barras activas) y los "container" el color de relleno (#020181 en Mely).
  static ColorScheme _softScheme(ArColors c) {
    final seeded = ColorScheme.fromSeed(
      seedColor: c.accent,
      brightness: Brightness.dark,
    );
    return seeded.copyWith(
      primary: c.accentText,
      onPrimary: c.background,
      primaryContainer: c.accentContainer,
      onPrimaryContainer: c.text,
      secondary: c.accentText,
      onSecondary: c.background,
      secondaryContainer: c.accentContainer,
      onSecondaryContainer: c.text,
      tertiary: c.text,
      onTertiary: c.background,
      tertiaryContainer: c.surface3,
      onTertiaryContainer: c.text,
      error: c.error,
      onError: c.background,
      errorContainer: c.errorContainer,
      onErrorContainer: c.text,
      surface: c.background,
      onSurface: c.text,
      onSurfaceVariant: c.textMuted,
      surfaceDim: c.background,
      surfaceBright: c.surface4,
      surfaceContainerLowest: c.background,
      surfaceContainerLow: c.surface1,
      surfaceContainer: c.surface2,
      surfaceContainerHigh: c.surface3,
      surfaceContainerHighest: c.surface4,
      // Bordes de campos y botones con contorno: algo más claros que las
      // líneas suaves para que se vean sobre el fondo casi negro.
      outline: Color.lerp(c.line, c.accentText, 0.35) ?? c.line,
      outlineVariant: c.lineSoft,
      inverseSurface: c.text,
      onInverseSurface: c.background,
      inversePrimary: c.deep,
      shadow: AbsoluteRedPalette.shadow,
      scrim: AbsoluteRedPalette.shadow,
      surfaceTint: AbsoluteRedPalette.transparent,
    );
  }

  /// [Mely / Personalizado] Tema con los componentes originales de Mornye
  /// (botones, barras deslizables, chips) pero con los colores, las
  /// tipografías y las opciones del tema elegido.
  static ThemeData _buildSoft({
    required ArThemeSettings ar,
    required bool useSystemFont,
    required String? customFamily,
  }) {
    final colors = ArColors.forSettings(ar);
    final on = ar.activeOptions;
    final isMely = ar.id == ArThemeId.mely;
    // Si el usuario eligió su fuente o la del sistema, se respeta; con la
    // opción de tipografías apagada, queda la original de la app.
    final custom = useSystemFont || customFamily != null;
    final themed = on.contains(ArOption.themeFonts) && !custom;
    final titleFamily = themed
        ? (isMely ? AbsoluteRedFonts.melyTitle : AbsoluteRedFonts.customTitle)
        : null;
    final textFamily = custom
        ? customFamily
        : (themed
              ? (isMely
                    ? AbsoluteRedFonts.melyText
                    : AbsoluteRedFonts.customText)
              : null);

    final base = AppTheme.dark(
      dynamicScheme: _softScheme(colors),
      isAmoled: false,
      useSystemFont: useSystemFont,
      fontFamily: textFamily,
    );

    // Títulos con su tipografía, un poco más grandes que el texto.
    // [Mornye Absolute Red] Barlow es algo angosta: con 1.04 alcanza (Bilbo
    // Swash Caps necesitaba 1.2).
    final titleScale = isMely ? 1.04 : 1.08;
    TextStyle? title(TextStyle? style) {
      if (style == null || titleFamily == null) return style;
      final size = style.fontSize;
      return style.copyWith(
        fontFamily: titleFamily,
        fontFamilyFallback: const <String>['Inter'],
        fontSize: size == null ? null : size * titleScale,
        // [Mornye Absolute Red] Barlow va en SemiBold (600), el grosor que se
        // empaqueta junto con el Bold; Dosis también usa 600.
        fontWeight: FontWeight.w600,
      );
    }

    final text = base.textTheme.copyWith(
      displayLarge: title(base.textTheme.displayLarge),
      displayMedium: title(base.textTheme.displayMedium),
      displaySmall: title(base.textTheme.displaySmall),
      headlineLarge: title(base.textTheme.headlineLarge),
      headlineMedium: title(base.textTheme.headlineMedium),
      headlineSmall: title(base.textTheme.headlineSmall),
      titleLarge: title(base.textTheme.titleLarge),
    );

    final tokens = (base.extension<AppTokens>() ?? AppTokens.standard);

    // [Opción "botones cuadrados"] Esquinas casi rectas en botones, tarjetas,
    // chips y diálogos. Apagada, quedan las formas originales de Mornye.
    final square = on.contains(ArOption.squareButtons);
    final squareShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AbsoluteRedThemes.radius),
    );
    ButtonStyle? squared(ButtonStyle? style) => square
        ? (style ?? const ButtonStyle()).copyWith(
            shape: WidgetStatePropertyAll<OutlinedBorder>(squareShape),
          )
        : style;

    // Botones rellenos: el color principal del tema (#020181 en Mely) con
    // texto claro; los roles "primary" quedan para texto e íconos.
    ButtonStyle filled(ButtonStyle? style) =>
        (squared(style) ?? const ButtonStyle()).copyWith(
          backgroundColor: WidgetStateProperty.resolveWith<Color?>(
            (states) => states.contains(WidgetState.disabled)
                ? colors.surface3
                : colors.accent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith<Color?>(
            (states) => states.contains(WidgetState.disabled)
                ? colors.textMuted
                : colors.onAccent,
          ),
        );

    return base.copyWith(
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.background,
      // Onda clásica: más liviana que el destello de Material 3.
      splashFactory: InkRipple.splashFactory,
      textTheme: text,
      primaryTextTheme: text,
      extensions: <ThemeExtension<dynamic>>[
        tokens,
        AbsoluteRedTheme(
          customFont: custom,
          id: ar.id,
          colors: colors,
          options: on,
          lyricsFamily: isMely
              ? AbsoluteRedFonts.melyLyrics
              : AbsoluteRedFonts.customLyrics,
          lyricsVariations: null,
          // [Mornye Absolute Red] Caveat y Alexandria son variables: respetan
          // el grosor y la altura de línea que pide cada pantalla.
          lyricsWeight: null,
          lyricsHeight: null,
        ),
      ],
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: colors.background,
        surfaceTintColor: AbsoluteRedPalette.transparent,
        scrolledUnderElevation: 0,
        titleTextStyle: title(base.appBarTheme.titleTextStyle),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: filled(base.filledButtonTheme.style),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: squared(base.elevatedButtonTheme.style),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: squared(base.outlinedButtonTheme.style),
      ),
      textButtonTheme: TextButtonThemeData(
        style: squared(base.textButtonTheme.style),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: squared(base.iconButtonTheme.style),
      ),
      floatingActionButtonTheme: base.floatingActionButtonTheme.copyWith(
        backgroundColor: colors.accent,
        foregroundColor: colors.onAccent,
        shape: square ? squareShape : null,
      ),
      cardTheme: square
          ? base.cardTheme.copyWith(shape: squareShape)
          : base.cardTheme,
      chipTheme: square
          ? base.chipTheme.copyWith(shape: squareShape)
          : base.chipTheme,
      dialogTheme: square
          ? base.dialogTheme.copyWith(shape: squareShape)
          : base.dialogTheme,
      navigationBarTheme: square
          ? base.navigationBarTheme.copyWith(indicatorShape: squareShape)
          : base.navigationBarTheme,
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
    // [Mely / Personalizado] El tema elegido y sus opciones.
    final ar = ref.watch(arThemeProvider);
    // [Mornye Absolute Red] Los widgets del escritorio de Android siguen al
    // tema elegido: se les mandan sus colores al abrir la app y cada vez que
    // cambia el tema (el servicio no repite el envío si no cambiaron).
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      unawaited(
        PlayerWidgetService.instance.publishThemeColors(
          ArColors.forSettings(ar).toWidgetColors(),
        ),
      );
    }
    final theme = AbsoluteRedThemes.build(
      useSystemFont: useSystemFont,
      customFamily: customFamily,
      ar: ar,
    );
    return builder(theme, theme, ThemeMode.dark);
  }
}
