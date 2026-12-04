// [Mornye Absolute Red] Efectos de terminal en intensidad "equilibrada".
// Qué hace: grano, líneas de barrido y viñeta estáticos; arranque corto con el
// logo; glitch breve al cambiar de canción; marco y fondo del reproductor.
// Para qué: dar la ambientación sin gastar batería ni afectar la fluidez.

import 'dart:math' as math;
import 'dart:ui' as ui show Gradient, PointMode, TileMode;

import 'package:material_ui/material_ui.dart';
import 'package:mornye/theme/absolute_red_theme.dart';

/// Capa de pantalla sobre toda la app. No intercepta toques y se pinta una
/// sola vez, así que no consume nada mientras se hace scroll.
class TerminalScreenOverlay extends StatelessWidget {
  const TerminalScreenOverlay({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    textDirection: TextDirection.ltr,
    children: [
      child,
      const Positioned.fill(
        child: IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _ScreenPainter(),
              isComplex: true,
              willChange: false,
            ),
          ),
        ),
      ),
    ],
  );
}

class _ScreenPainter extends CustomPainter {
  const _ScreenPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    // Líneas de barrido cada 3 px lógicos: un degradado repetido en una sola
    // orden de dibujo, para no cargar la GPU.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          const Offset(0, 3),
          const [
            AbsoluteRedPalette.scanline,
            AbsoluteRedPalette.scanline,
            AbsoluteRedPalette.transparent,
            AbsoluteRedPalette.transparent,
          ],
          const [0, 0.34, 0.34, 1],
          ui.TileMode.repeated,
        ),
    );
    // Grano fijo (semilla constante para que no parpadee).
    final random = math.Random(21);
    final count = (size.width * size.height / 260).clamp(0, 4000).toInt();
    canvas.drawPoints(
      ui.PointMode.points,
      [
        for (var i = 0; i < count; i++)
          Offset(
            random.nextDouble() * size.width,
            random.nextDouble() * size.height,
          ),
      ],
      Paint()
        ..color = AbsoluteRedPalette.grain
        ..strokeWidth = 1,
    );
    // Viñeta suave en los bordes.
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          radius: 1.1,
          colors: [AbsoluteRedPalette.transparent, AbsoluteRedPalette.vignette],
          stops: [0.65, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_ScreenPainter oldDelegate) => false;
}

/// Animación de arranque (~1,6 s). Se muestra una vez por apertura, se salta
/// con un toque y se omite si Android tiene las animaciones desactivadas.
class TerminalBootSplash extends StatefulWidget {
  const TerminalBootSplash({super.key, required this.child});

  final Widget child;

  /// Solo se arranca una vez por proceso, no en cada reconstrucción.
  static bool _played = false;

  @override
  State<TerminalBootSplash> createState() => _TerminalBootSplashState();
}

class _TerminalBootSplashState extends State<TerminalBootSplash>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _visible = false;
  bool _checked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_checked) return;
    _checked = true;
    if (TerminalBootSplash._played || MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    TerminalBootSplash._played = true;
    _visible = true;
    _controller =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 1600),
          )
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) _finish();
          })
          ..forward();
  }

  void _finish() {
    if (mounted && _visible) setState(() => _visible = false);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    // La app carga por debajo mientras corre la animación.
    return Stack(
      fit: StackFit.passthrough,
      textDirection: TextDirection.ltr,
      children: [
        widget.child,
        if (_visible && controller != null)
          Positioned.fill(
            child: GestureDetector(
              onTap: _finish,
              child: AnimatedBuilder(
                animation: controller,
                builder: (context, _) => _BootFrame(t: controller.value),
              ),
            ),
          ),
      ],
    );
  }
}

class _BootFrame extends StatelessWidget {
  const _BootFrame({required this.t});

  final double t;

  @override
  Widget build(BuildContext context) {
    final spanish =
        Localizations.maybeLocaleOf(context)?.languageCode == 'es';
    final ready = t >= 0.65;
    final status = spanish
        ? (ready ? 'ESTADO: INICIADO' : 'ESTADO: INICIALIZANDO')
        : (ready ? 'STATUS: ONLINE' : 'STATUS: BOOTING');
    // Entra rápido y se desvanece en el último 15 %.
    final opacity = t < 0.85 ? 1.0 : ((1 - t) / 0.15).clamp(0.0, 1.0);
    const mono = TextStyle(
      fontFamily: AbsoluteRedFonts.mono,
      fontSize: 12,
      letterSpacing: 2,
      color: AbsoluteRedPalette.paperMuted,
      decoration: TextDecoration.none,
    );
    return Opacity(
      opacity: opacity,
      child: ColoredBox(
        color: AbsoluteRedPalette.black,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                absoluteRedLogoAsset,
                width: 132,
                color: AbsoluteRedPalette.red,
                colorBlendMode: BlendMode.srcIn,
                opacity: AlwaysStoppedAnimation((t * 3).clamp(0.0, 1.0)),
              ),
              const SizedBox(height: 28),
              const Text(
                'MORNYE // ABSOLUTE RED',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AbsoluteRedFonts.display,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.4,
                  color: AbsoluteRedPalette.red,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: 200,
                height: 6,
                child: CustomPaint(
                  painter: _BootBarPainter((t / 0.65).clamp(0.0, 1.0)),
                ),
              ),
              const SizedBox(height: 12),
              Text(status, style: mono),
            ],
          ),
        ),
      ),
    );
  }
}

/// Barra de carga por bloques.
class _BootBarPainter extends CustomPainter {
  const _BootBarPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const blocks = 24;
    final step = size.width / blocks;
    final filled = (progress * blocks).round();
    final on = Paint()..color = AbsoluteRedPalette.red;
    final off = Paint()..color = AbsoluteRedPalette.redLineSoft;
    for (var i = 0; i < blocks; i++) {
      canvas.drawRect(
        Rect.fromLTWH(i * step, 0, step - 2, size.height),
        i < filled ? on : off,
      );
    }
  }

  @override
  bool shouldRepaint(_BootBarPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Glitch breve (220 ms) cuando cambia [trigger]: al cambiar de canción.
class TerminalGlitch extends StatefulWidget {
  const TerminalGlitch({super.key, required this.trigger, required this.child});

  final Object trigger;
  final Widget child;

  @override
  State<TerminalGlitch> createState() => _TerminalGlitchState();
}

class _TerminalGlitchState extends State<TerminalGlitch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    value: 1,
  );

  @override
  void didUpdateWidget(TerminalGlitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger &&
        !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _GlitchPainter(_controller),
    child: widget.child,
  );
}

class _GlitchPainter extends CustomPainter {
  _GlitchPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    if (t >= 1 || size.isEmpty) return;
    // Barras horizontales rojas y negras que saltan y se apagan.
    final random = math.Random((t * 8).floor() + 7);
    for (var i = 0; i < 7; i++) {
      final height = 2 + random.nextDouble() * size.height * 0.05;
      final top = random.nextDouble() * (size.height - height);
      final shift = (random.nextDouble() - 0.5) * 24 * (1 - t);
      canvas.drawRect(
        Rect.fromLTWH(shift, top, size.width, height),
        Paint()
          ..color = (i.isEven
                  ? AbsoluteRedPalette.red
                  : AbsoluteRedPalette.black)
              .withValues(alpha: 0.55 * (1 - t)),
      );
    }
  }

  @override
  bool shouldRepaint(_GlitchPainter oldDelegate) =>
      oldDelegate.animation != animation;
}

/// Cuatro esquinas rojas alrededor de la carátula.
class TerminalCornerFrame extends StatelessWidget {
  const TerminalCornerFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: const _CornerPainter(),
    child: Padding(padding: const EdgeInsets.all(10), child: child),
  );
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final arm = math.min(size.shortestSide * 0.12, 28.0);
    final paint = Paint()
      ..color = AbsoluteRedPalette.red
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(1, arm)
      ..lineTo(1, 1)
      ..lineTo(arm, 1)
      ..moveTo(w - arm, 1)
      ..lineTo(w - 1, 1)
      ..lineTo(w - 1, arm)
      ..moveTo(w - 1, h - arm)
      ..lineTo(w - 1, h - 1)
      ..lineTo(w - arm, h - 1)
      ..moveTo(arm, h - 1)
      ..lineTo(1, h - 1)
      ..lineTo(1, h - arm);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CornerPainter oldDelegate) => false;
}

/// Fondo del reproductor: cuadrícula táctica tenue y halo rojo.
class TerminalGridBackdrop extends StatelessWidget {
  const TerminalGridBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    textDirection: TextDirection.ltr,
    children: [
      // Capa propia: la barra de progreso no obliga a repintar la cuadrícula.
      const Positioned.fill(
        child: RepaintBoundary(
          child: CustomPaint(painter: _GridPainter(), isComplex: true),
        ),
      ),
      child,
    ],
  );
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.35),
          radius: 0.9,
          colors: [AbsoluteRedPalette.redGlow, AbsoluteRedPalette.transparent],
        ).createShader(rect),
    );
    final line = Paint()
      ..color = AbsoluteRedPalette.redGrid
      ..strokeWidth = 1;
    for (var x = 0.0; x <= size.width; x += 32) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    for (var y = 0.0; y <= size.height; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => false;
}

/// Barra de progreso por segmentos: llenos en rojo, vacíos tenues.
class TerminalSliderTrackShape extends SliderTrackShape
    with BaseSliderTrackShape {
  const TerminalSliderTrackShape();

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 2,
  }) {
    final track = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    if (track.width <= 0) return;
    final active = Paint()
      ..color = sliderTheme.activeTrackColor ?? AbsoluteRedPalette.red;
    final inactive = Paint()
      ..color =
          sliderTheme.inactiveTrackColor ?? AbsoluteRedPalette.redLineSoft;
    const segment = 4.0;
    const gap = 2.0;
    final canvas = context.canvas;
    final ltr = textDirection == TextDirection.ltr;
    for (var x = track.left; x < track.right; x += segment + gap) {
      final rect = Rect.fromLTRB(
        x,
        track.top,
        math.min(x + segment, track.right),
        track.bottom,
      );
      final filled = ltr ? x < thumbCenter.dx : x >= thumbCenter.dx;
      canvas.drawRect(rect, filled ? active : inactive);
    }
  }
}

/// Cursor vertical en lugar del círculo.
class TerminalSliderThumbShape extends SliderComponentShape {
  const TerminalSliderThumbShape();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(6, 22);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    // Se agranda apenas mientras se arrastra.
    final grow = activationAnimation.value * 2;
    context.canvas.drawRect(
      Rect.fromCenter(center: center, width: 4 + grow, height: 20 + grow * 2),
      Paint()..color = sliderTheme.thumbColor ?? AbsoluteRedPalette.red,
    );
  }
}
