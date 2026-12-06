// [Mornye Absolute Red] Sección "Tema" de Ajustes → Apariencia.
// Qué hace: deja elegir entre los temas xB, Mely y Personalizado, elegir el
// color del tema Personalizado y activar o desactivar las opciones de cada
// tema (botones cuadrados, animaciones suaves, modo ligero, etc.).
// Para qué: reemplaza al selector claro/oscuro/sistema del original, que no
// aplica porque los tres temas son siempre oscuros.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mornye/providers/ar_theme_provider.dart';
import 'package:mornye/theme/absolute_red_theme.dart';
import 'package:mornye/theme/ar_theme_settings.dart';
import 'package:mornye/utils/adaptive_layout.dart';
import 'package:mornye/widgets/settings_group.dart';

/// Textos de esta sección: español si la app está en español, si no inglés.
/// (Son pocos y propios de Absolute Red, por eso no pasan por los .arb.)
String _t(BuildContext context, String es, String en) =>
    Localizations.maybeLocaleOf(context)?.languageCode == 'es' ? es : en;

/// Textos de cada opción: título y descripción.
(String, String) _optionText(BuildContext context, ArOption option) {
  switch (option) {
    case ArOption.squareButtons:
      return (
        _t(context, 'Botones cuadrados', 'Square buttons'),
        _t(
          context,
          'Esquinas casi rectas en botones, tarjetas y chips.',
          'Nearly square corners on buttons, cards and chips.',
        ),
      );
    case ArOption.softAnimations:
      return (
        _t(context, 'Animaciones suaves', 'Soft animations'),
        _t(
          context,
          'Transiciones tranquilas entre pantallas.',
          'Calm transitions between screens.',
        ),
      );
    case ArOption.lightMode:
      return (
        _t(context, 'Modo ligero', 'Light mode'),
        _t(
          context,
          'Sin animaciones ni ondas. Recomendado en teléfonos lentos.',
          'No animations or ripples. Recommended on slow phones.',
        ),
      );
    case ArOption.screenEffects:
      return (
        _t(context, 'Efectos de pantalla', 'Screen effects'),
        _t(
          context,
          'Líneas de barrido, grano y viñeta de terminal.',
          'Terminal scanlines, grain and vignette.',
        ),
      );
    case ArOption.bootSplash:
      return (
        _t(context, 'Animación de arranque', 'Startup animation'),
        _t(
          context,
          'Pantalla de inicio al abrir la app.',
          'Intro screen when the app opens.',
        ),
      );
    case ArOption.lyricsThemeFont:
      return (
        _t(context, 'Tipografía del tema en las letras', 'Theme lyrics font'),
        _t(
          context,
          'Usa la fuente del tema en las letras de las canciones.',
          'Uses the theme font for song lyrics.',
        ),
      );
    case ArOption.pureBlack:
      return (
        _t(context, 'Fondo negro puro', 'Pure black background'),
        _t(
          context,
          'Negro #000000 en lugar de casi negro con un velo de color.',
          'Black #000000 instead of near-black with a colour tint.',
        ),
      );
    case ArOption.uppercaseTitles:
      return (
        _t(context, 'Títulos en mayúsculas', 'Uppercase titles'),
        _t(
          context,
          'Escribe los títulos de pantalla en MAYÚSCULAS.',
          'Writes screen titles in UPPERCASE.',
        ),
      );
    case ArOption.themeFonts:
      return (
        _t(context, 'Tipografías del tema', 'Theme fonts'),
        _t(
          context,
          'Títulos y textos con las fuentes del tema. Apagado: tipografía original.',
          'Titles and text in the theme fonts. Off: the original typeface.',
        ),
      );
  }
}

/// Opciones que se muestran en cada tema, en este orden. Las que no tienen
/// efecto en un tema se ocultan (por ejemplo, los efectos de terminal en
/// Mely siguen disponibles porque se pueden activar a gusto).
const List<ArOption> _optionOrder = <ArOption>[
  ArOption.squareButtons,
  ArOption.softAnimations,
  ArOption.lightMode,
  ArOption.screenEffects,
  ArOption.bootSplash,
  ArOption.uppercaseTitles,
  ArOption.themeFonts,
  ArOption.lyricsThemeFont,
  ArOption.pureBlack,
];

/// Íconos (fonts.google.com/icons) de cada opción.
IconData _optionIcon(ArOption option) {
  switch (option) {
    case ArOption.squareButtons:
      return Icons.crop_square;
    case ArOption.softAnimations:
      return Icons.waves;
    case ArOption.lightMode:
      return Icons.bolt;
    case ArOption.screenEffects:
      return Icons.scanner;
    case ArOption.bootSplash:
      return Icons.power_settings_new;
    case ArOption.lyricsThemeFont:
      return Icons.lyrics_outlined;
    case ArOption.pureBlack:
      return Icons.contrast;
    case ArOption.uppercaseTitles:
      return Icons.title;
    case ArOption.themeFonts:
      return Icons.font_download_outlined;
  }
}

/// Franjas de las secciones de tema de Apariencia.
List<Widget> arThemeSettingsSlivers(BuildContext context, WidgetRef ref) {
  final settings = ref.watch(arThemeProvider);
  final notifier = ref.read(arThemeProvider.notifier);
  final colors = ArColors.forSettings(settings);
  final inset = 16 + wideListInset(context);

  return [
    ...settingsSectionSlivers(
      title: _t(context, 'Tema', 'Theme'),
      connected: true,
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: SettingsSegmentedChoice<ArThemeId>(
            selected: settings.id,
            onChanged: notifier.setTheme,
            options: [
              SettingsSegmentOption(
                value: ArThemeId.xb,
                icon: Icons.terminal,
                label: 'xB',
              ),
              SettingsSegmentOption(
                value: ArThemeId.mely,
                icon: Icons.water_drop_outlined,
                label: 'Mely',
              ),
              SettingsSegmentOption(
                value: ArThemeId.custom,
                icon: Icons.palette_outlined,
                label: _t(context, 'Personalizado', 'Custom'),
              ),
            ],
          ),
        ),
        SettingsItem(
          icon: Icons.info_outline,
          title: switch (settings.id) {
            ArThemeId.xb => _t(
              context,
              'Terminal negro y rojo',
              'Black and red terminal',
            ),
            ArThemeId.mely => _t(
              context,
              'Azules muy oscuros, ambiente calmado',
              'Deep blues, calm mood',
            ),
            ArThemeId.custom => _t(
              context,
              'Fondo casi negro con el color que elijas',
              'Near-black with the colour you choose',
            ),
          },
          showDivider: false,
        ),
      ],
    ),
    // Vista previa de la paleta del tema elegido.
    SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: inset, vertical: 8),
        child: _PalettePreview(colors: colors),
      ),
    ),
    if (settings.id == ArThemeId.custom)
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(inset, 8, inset, 8),
          child: _ArColorPicker(
            color: Color(settings.customAccent),
            // El tema se reconstruye al soltar, no mientras se arrastra: así
            // el selector es fluido incluso en teléfonos lentos.
            onCommitted: notifier.setCustomAccent,
          ),
        ),
      ),
    ...settingsSectionSlivers(
      title: _t(context, 'Opciones del tema', 'Theme options'),
      connected: true,
      children: [
        for (final option in _optionOrder)
          SettingsSwitchItem(
            key: ValueKey('ar-option-${option.name}'),
            icon: _optionIcon(option),
            title: _optionText(context, option).$1,
            subtitle: _optionText(context, option).$2,
            value: settings.option(option),
            onChanged: (value) => notifier.setOption(option, value),
          ),
        SettingsItem(
          icon: Icons.restart_alt,
          title: _t(
            context,
            'Restablecer opciones de este tema',
            "Reset this theme's options",
          ),
          onTap: notifier.resetOptions,
          showDivider: false,
        ),
      ],
    ),
  ];
}

/// Franja con los colores principales del tema (fondo, superficies, relleno,
/// tinta y texto).
class _PalettePreview extends StatelessWidget {
  const _PalettePreview({required this.colors});

  final ArColors colors;

  @override
  Widget build(BuildContext context) {
    final border = Theme.of(context).colorScheme.outlineVariant;
    final swatches = <Color>[
      colors.background,
      colors.surface2,
      colors.surface4,
      colors.accent,
      colors.accentText,
      colors.text,
    ];
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: SizedBox(
          height: 44,
          child: Row(
            children: [
              for (final color in swatches)
                Expanded(child: ColoredBox(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Selector de color (tono, intensidad y brillo) más colores rápidos.
class _ArColorPicker extends StatefulWidget {
  const _ArColorPicker({required this.color, required this.onCommitted});

  final Color color;
  final ValueChanged<Color> onCommitted;

  @override
  State<_ArColorPicker> createState() => _ArColorPickerState();
}

class _ArColorPickerState extends State<_ArColorPicker> {
  late HSVColor _hsv = HSVColor.fromColor(widget.color);

  @override
  void didUpdateWidget(_ArColorPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Un cambio de afuera (color rápido o restablecer) actualiza los controles.
    if (widget.color.toARGB32() != oldWidget.color.toARGB32() &&
        widget.color.toARGB32() != _hsv.toColor().toARGB32()) {
      _hsv = HSVColor.fromColor(widget.color);
    }
  }

  void _commit() => widget.onCommitted(_hsv.toColor());

  String get _hex =>
      '#${(_hsv.toColor().toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hue = _hsv.hue;
    final sat = _hsv.saturation;
    final val = _hsv.value;
    HSVColor at({double? h, double? s, double? v}) =>
        HSVColor.fromAHSV(1, h ?? hue, s ?? sat, v ?? val);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _hsv.toColor(),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: scheme.outline),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _t(context, 'Color del tema', 'Theme colour'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  _hex,
                  style: TextStyle(
                    fontFamily: context.monoFontFamily,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _GradientSlider(
              label: _t(context, 'Tono', 'Hue'),
              value: hue,
              max: 360,
              colors: [
                for (var h = 0; h <= 360; h += 60) at(h: h.toDouble()).toColor(),
              ],
              onChanged: (v) => setState(() => _hsv = at(h: v)),
              onChangeEnd: _commit,
            ),
            _GradientSlider(
              label: _t(context, 'Intensidad', 'Saturation'),
              value: sat,
              max: 1,
              colors: [at(s: 0).toColor(), at(s: 1).toColor()],
              onChanged: (v) => setState(() => _hsv = at(s: v)),
              onChangeEnd: _commit,
            ),
            _GradientSlider(
              label: _t(context, 'Brillo', 'Brightness'),
              value: val,
              max: 1,
              colors: [at(v: 0).toColor(), at(v: 1).toColor()],
              onChanged: (v) => setState(() => _hsv = at(v: v)),
              onChangeEnd: _commit,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final preset in kArAccentPresets)
                  _PresetSwatch(
                    color: Color(preset),
                    selected: widget.color.toARGB32() == preset,
                    onTap: () {
                      setState(() => _hsv = HSVColor.fromColor(Color(preset)));
                      widget.onCommitted(Color(preset));
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Deslizador con el degradado del valor que controla como pista.
class _GradientSlider extends StatelessWidget {
  const _GradientSlider({
    required this.label,
    required this.value,
    required this.max,
    required this.colors,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final String label;
  final double value;
  final double max;
  final List<Color> colors;
  final ValueChanged<double> onChanged;
  final VoidCallback onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        SizedBox(
          height: 36,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Pista con degradado (detrás del deslizador transparente).
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: colors),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const SizedBox(height: 12, width: double.infinity),
                ),
              ),
              SliderTheme(
                data: SliderThemeData(
                  trackHeight: 12,
                  trackShape: const RoundedRectSliderTrackShape(),
                  activeTrackColor: AbsoluteRedPalette.transparent,
                  inactiveTrackColor: AbsoluteRedPalette.transparent,
                  thumbColor: scheme.onSurface,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 11,
                  ),
                  overlayColor: AbsoluteRedPalette.transparent,
                  showValueIndicator: ShowValueIndicator.never,
                ),
                child: Slider(
                  value: value.clamp(0.0, max),
                  max: max,
                  onChanged: onChanged,
                  onChangeEnd: (_) => onChangeEnd(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Color rápido: círculo con aro cuando está elegido.
class _PresetSwatch extends StatelessWidget {
  const _PresetSwatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).toUpperCase()}',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? scheme.onSurface : scheme.outlineVariant,
              width: selected ? 3 : 1,
            ),
          ),
        ),
      ),
    );
  }
}
