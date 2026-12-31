import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../theme/app_colors.dart';

/// Modern geometric LEXIVA logo mark with optional wordmark.
class LexivaLogo extends StatelessWidget {
  const LexivaLogo({
    super.key,
    this.size = 40,
    this.showWordmark = true,
    this.wordmarkColor,
  });

  final double size;
  final bool showWordmark;
  final Color? wordmarkColor;

  @override
  Widget build(BuildContext context) {
    final textColor = wordmarkColor ?? Theme.of(context).colorScheme.onSurface;

    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.28),
            blurRadius: size * 0.3,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _LexivaMarkPainter(),
      ),
    );

    if (!showWordmark) return mark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(width: size * 0.3),
        Text(
          AppConstants.appName,
          style: TextStyle(
            color: textColor,
            fontSize: size * 0.52,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.6,
          ),
        ),
      ],
    );
  }
}

class _LexivaMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.13
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Stylized geometric "L" with an upward accent node.
    final path = Path()
      ..moveTo(w * 0.34, h * 0.26)
      ..lineTo(w * 0.34, h * 0.72)
      ..lineTo(w * 0.68, h * 0.72);
    canvas.drawPath(path, paint);

    final dotPaint = Paint()
      ..color = AppColors.secondaryLight
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.67, h * 0.33), w * 0.085, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
