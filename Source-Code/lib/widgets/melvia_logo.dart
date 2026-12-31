import 'package:material_ui/material_ui.dart';

import '../themes/app_colors.dart';
import '../themes/app_spacing.dart';

/// Reusable Melvia brand emblem and optional wordmark.
class MelviaLogo extends StatelessWidget {
  const MelviaLogo({
    super.key,
    this.size = 64,
    this.showWordmark = false,
    this.tagline,
    this.onGradient = false,
  });

  final double size;
  final bool showWordmark;
  final String? tagline;
  final bool onGradient;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: onGradient ? null : AppColors.brandGradient,
        color: onGradient ? Colors.white.withValues(alpha: 0.16) : null,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: onGradient
            ? null
            : [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.28),
                  blurRadius: size * 0.35,
                  offset: Offset(0, size * 0.12),
                ),
              ],
      ),
      padding: EdgeInsets.all(size * 0.22),
      child: CustomPaint(
        painter: _MelviaMarkPainter(
          color: Colors.white,
        ),
      ),
    );

    if (!showWordmark) return mark;

    final titleColor = onGradient
        ? Colors.white
        : Theme.of(context).colorScheme.onSurface;
    final subtitleColor = onGradient
        ? Colors.white.withValues(alpha: 0.85)
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Melvia',
          style: textTheme.displayMedium?.copyWith(
            color: titleColor,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
          ),
        ),
        if (tagline != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            tagline!,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: subtitleColor,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ],
    );
  }
}

class _MelviaMarkPainter extends CustomPainter {
  const _MelviaMarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.16
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Flowing geometric "M" emblem
    final path = Path()
      ..moveTo(w * 0.12, h * 0.82)
      ..lineTo(w * 0.12, h * 0.24)
      ..quadraticBezierTo(w * 0.12, h * 0.10, w * 0.26, h * 0.22)
      ..lineTo(w * 0.50, h * 0.54)
      ..lineTo(w * 0.74, h * 0.22)
      ..quadraticBezierTo(w * 0.88, h * 0.10, w * 0.88, h * 0.24)
      ..lineTo(w * 0.88, h * 0.82);

    canvas.drawPath(path, strokePaint);

    // Subtle accent dot representing clarity/harmony
    final dotPaint = Paint()
      ..color = color.withValues(alpha: 0.92)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.50, h * 0.80), w * 0.08, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _MelviaMarkPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
