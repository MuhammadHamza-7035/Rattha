import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';

/// Lightweight falling-confetti celebration layer.
///
/// Wrap the celebratory surface; ignores pointer events. Motion is skipped
/// when the platform asks to reduce animations.
class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({
    super.key,
    required this.child,
    this.playing = true,
    this.particleCount = 28,
  });

  final Widget child;
  final bool playing;
  final int particleCount;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    _particles = _buildParticles(widget.particleCount);
    if (widget.playing) {
      _controller.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!widget.playing) {
      _controller.stop();
    } else if (reduceMotion) {
      _controller
        ..stop()
        ..value = 0.35;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playing != oldWidget.playing) {
      if (widget.playing) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_Particle> _buildParticles(int count) {
    final random = math.Random(42);
    return List<_Particle>.generate(count, (index) {
      return _Particle(
        x: random.nextDouble(),
        delay: random.nextDouble(),
        speed: 0.35 + random.nextDouble() * 0.55,
        size: 5 + random.nextDouble() * 5,
        spin: (random.nextDouble() - 0.5) * 6,
        colorIndex: random.nextInt(5),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final palette = <Color>[
      colors.amber,
      colors.mint,
      colors.streak,
      colors.ansEasy,
      colors.teal,
    ];

    return Stack(
      children: [
        widget.child,
        if (widget.playing)
          Positioned.fill(
            child: IgnorePointer(
              child: ClipRect(
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      return CustomPaint(
                        painter: _ConfettiPainter(
                          particles: _particles,
                          palette: palette,
                          progress: _controller.value,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

@immutable
class _Particle {
  const _Particle({
    required this.x,
    required this.delay,
    required this.speed,
    required this.size,
    required this.spin,
    required this.colorIndex,
  });

  final double x;
  final double delay;
  final double speed;
  final double size;
  final double spin;
  final int colorIndex;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({
    required this.particles,
    required this.palette,
    required this.progress,
  });

  final List<_Particle> particles;
  final List<Color> palette;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final particle in particles) {
      final travel = (progress * particle.speed + particle.delay) % 1.0;
      final y = travel * (size.height + 40) - 20;
      final wobble = math.sin((progress * 2 * math.pi) + particle.delay * 12);
      final x = particle.x * size.width + wobble * 12;
      paint.color = palette[particle.colorIndex % palette.length];
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(particle.spin * progress * 2 * math.pi);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: particle.size,
            height: particle.size * 0.7,
          ),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.palette != palette;
  }
}
