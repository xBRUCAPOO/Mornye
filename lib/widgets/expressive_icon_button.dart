import 'package:material_ui/material_ui.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:mornye/theme/absolute_red_theme.dart';
import 'package:mornye/theme/material_expressive.dart';
import 'package:mornye/widgets/absolute_red/terminal_effects.dart';
import 'package:mornye/widgets/app_icon.dart';
import 'package:mornye/widgets/expressive_button_group.dart';

/// Compact expressive transport/header actions with the same accessible target
/// and tooltip as the standard Material fallback.
class ExpressiveIconButton extends StatelessWidget {
  const ExpressiveIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected,
    this.size = 48,
    this.width,
    this.iconSize = 24,
    this.foregroundColor,
    this.backgroundColor,
  });

  final Widget icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool? selected;
  final double size;

  /// Wider than [size] tall for a pill, as a button group's segments are;
  /// square by default.
  final double? width;
  final double iconSize;
  final Color? foregroundColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final icon = symbolIconWidget(this.icon);
    final fill = expressiveFill(
      Theme.of(context).colorScheme,
      foregroundColor,
      backgroundColor,
    );
    if (!materialExpressiveEnabled(context)) {
      // [Mornye Absolute Red] El botón principal (reproducir/pausar) no es un
      // bloque rojo relleno: fondo negro, aro e icono rojos y esquinas rectas.
      final scheme = Theme.of(context).colorScheme;
      final terminal =
          context.isAbsoluteRed && backgroundColor == scheme.primary;
      final ring = WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? scheme.outlineVariant
            : scheme.primary,
      );
      // [Mornye Absolute Red] Botones con fondo o con estado encendido: marco
      // "aro + brillo" para que se note cuál está seleccionado.
      final on = selected == true;
      final framed =
          context.isAbsoluteRed && !terminal && (backgroundColor != null || on);
      final frame = WidgetStateProperty.resolveWith<OutlinedBorder>(
        (states) => TerminalToggleBorder(
          selected: on && !states.contains(WidgetState.disabled),
        ),
      );
      final lit = WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? scheme.onSurface.withValues(alpha: 0.38)
            : scheme.primary,
      );
      return IconButton(
        icon: framed && on && onPressed != null
            ? IconTheme.merge(
                data: const IconThemeData(shadows: terminalIconGlow),
                child: icon,
              )
            : icon,
        iconSize: iconSize,
        tooltip: tooltip,
        onPressed: onPressed,
        isSelected: selected,
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size(width ?? size, size)),
          foregroundColor: terminal
              ? ring
              : framed && on
              ? lit
              : fill.foregroundColor,
          backgroundColor: terminal || framed
              ? WidgetStatePropertyAll(scheme.surface)
              : fill.backgroundColor,
          side: terminal
              ? WidgetStateProperty.resolveWith(
                  (states) => BorderSide(
                    color: states.contains(WidgetState.disabled)
                        ? scheme.outlineVariant
                        : scheme.primary,
                    width: 1.5,
                  ),
                )
              : null,
          shape: terminal
              ? const WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(AbsoluteRedThemes.radius),
                    ),
                  ),
                )
              : framed
              ? frame
              : null,
        ),
      );
    }
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      // One labeled node instead of a label plus an unnamed tap target.
      child: MergeSemantics(
        child: MaterialExpressiveScope(
          child: M3EIconButton(
            icon: IconTheme.merge(
              data: IconThemeData(size: iconSize),
              child: icon,
            ),
            semanticLabel: tooltip,
            onPressed: onPressed,
            isSelected: selected,
            // Widens with an expressive button group's squish.
            visualSize: Size(
              ExpressiveButtonGroupSlot.widthOf(context) ?? width ?? size,
              size,
            ),
            variant: backgroundColor == null
                ? M3EIconButtonVariant.standard
                : M3EIconButtonVariant.filled,
            decoration: fill,
          ),
        ),
      ),
    );
  }
}

/// Icon button colors that fade like Material's when disabled. Without a
/// [background] the button stays transparent.
M3EIconButtonDecoration expressiveFill(
  ColorScheme scheme,
  Color? foreground,
  Color? background,
) => M3EIconButtonDecoration(
  foregroundColor: WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.disabled)
        ? scheme.onSurface.withValues(alpha: 0.38)
        : foreground,
  ),
  backgroundColor: WidgetStateProperty.resolveWith(
    (states) => background == null
        ? Colors.transparent
        : states.contains(WidgetState.disabled)
        ? scheme.onSurface.withValues(alpha: 0.12)
        : background,
  ),
);
