import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';

/// Fill colour variants for [RProgressBar].
enum RProgressVariant { teal, amber }

/// Candy-striped chunky progress bar.
class RProgressBar extends StatelessWidget {
  const RProgressBar({
    super.key,
    required this.value,
    this.variant = RProgressVariant.teal,
    this.semanticLabel,
  });

  final double value;
  final RProgressVariant variant;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fraction = value.clamp(0.0, 1.0);
    final fill = variant == RProgressVariant.amber ? colors.amber : colors.mint;

    return Semantics(
      label: semanticLabel,
      value: '${(fraction * 100).round()}%',
      child: Container(
        height: 12,
        decoration: BoxDecoration(
          color: colors.elevated,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: colors.line, width: 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    bottom: 0,
                    width: constraints.maxWidth * fraction,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      decoration: BoxDecoration(color: fill),
                      child: CustomPaint(
                        painter: _StripePainter(
                          color: colors.btnPrimaryInk.withValues(alpha: 0.24),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _StripePainter extends CustomPainter {
  const _StripePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final height = size.height;
    for (var x = -height; x < size.width + height; x += 12) {
      final path = Path()
        ..moveTo(x, 0)
        ..lineTo(x + 6, 0)
        ..lineTo(x + 6 - height, height)
        ..lineTo(x - height, height)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StripePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
