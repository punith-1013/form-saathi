import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../data/guided_form_strings.dart';
import '../models/guided_form_template.dart';
import '../services/form_matcher.dart';

/// Computer Graphics (CG) dynamic bounding-box overlay painted on top of
/// the displayed scanned form image rect.
///
/// Features:
/// - Translucent spotlight cutout (`PathFillType.evenOdd`) focusing the active box
/// - Glowing cyan/teal active border with crisp L-bracket corner ticks
/// - Floating pill badge (`FILL THIS SECTION` / `ಇಲ್ಲಿ ಭರ್ತಿ ಮಾಡಿ`) above active box
/// - Subtle green tint + checkmark badge for completed steps
/// - Low-opacity dashed outline for upcoming steps
class FormOverlayPainter extends CustomPainter {
  FormOverlayPainter({
    required this.steps,
    required this.currentStepIndex,
    required this.animatedActiveRect,
    required this.imageRect,
    required this.language,
    this.showBadge = true,
  });

  final List<FormSectionStep> steps;
  final int currentStepIndex;

  /// Smoothly interpolated normalized rect (`0.0..1.0`) for the active box.
  final Rect animatedActiveRect;

  /// Exact `BoxFit.contain` display rect of the scanned image.
  final Rect imageRect;
  final String language;
  final bool showBadge;

  static const Color _activeCyan = Color(0xFF22D3EE);
  static const Color _activeDeepTeal = Color(0xFF0E7490);
  static const Color _completedGreen = Color(0xFF22C55E);
  static const Color _badgeBg = Color(0xFFE0F7FA);

  @override
  void paint(Canvas canvas, Size size) {
    if (steps.isEmpty || imageRect.isEmpty) return;

    final activeScreenRect = FormMatcher.denormalizeRect(
      animatedActiveRect,
      imageRect,
    );
    final activeRRect = RRect.fromRectAndRadius(
      activeScreenRect,
      const Radius.circular(8),
    );

    // 1. Subtle outer framing corner marks on the scanned image rect.
    _drawFrameCornerMarks(canvas, imageRect);

    // 2. Spotlight cutout mask (`PathFillType.evenOdd`).
    final maskPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(activeRRect);
    final maskPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.44)
      ..style = PaintingStyle.fill;
    canvas.drawPath(maskPath, maskPaint);

    // 3. Draw completed & upcoming step boxes.
    for (var i = 0; i < steps.length; i++) {
      if (i == currentStepIndex) continue;
      final rect = FormMatcher.denormalizeRect(
        steps[i].normalizedRect,
        imageRect,
      );
      if (i < currentStepIndex) {
        _drawCompletedStep(canvas, rect);
      } else {
        _drawUpcomingStep(canvas, rect);
      }
    }

    // 4. Draw glowing active step box + inner highlight strip + L-brackets.
    _drawActiveStep(canvas, activeScreenRect, activeRRect);

    // 5. Floating pill badge above the active box.
    if (showBadge) _drawFloatingBadge(canvas, activeScreenRect, size);
  }

  void _drawFrameCornerMarks(Canvas canvas, Rect rect) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const len = 14.0;
    const inset = 6.0;
    final l = rect.left + inset;
    final t = rect.top + inset;
    final r = rect.right - inset;
    final b = rect.bottom - inset;

    // Top-left
    canvas.drawLine(Offset(l, t), Offset(l + len, t), paint);
    canvas.drawLine(Offset(l, t), Offset(l, t + len), paint);
    // Top-right
    canvas.drawLine(Offset(r - len, t), Offset(r, t), paint);
    canvas.drawLine(Offset(r, t), Offset(r, t + len), paint);
    // Bottom-left
    canvas.drawLine(Offset(l, b - len), Offset(l, b), paint);
    canvas.drawLine(Offset(l, b), Offset(l + len, b), paint);
    // Bottom-right
    canvas.drawLine(Offset(r - len, b), Offset(r, b), paint);
    canvas.drawLine(Offset(r, b - len), Offset(r, b), paint);
  }

  void _drawCompletedStep(Canvas canvas, Rect rect) {
    final rRect = RRect.fromRectAndRadius(rect, const Radius.circular(6));

    // Faint green tint
    canvas.drawRRect(
      rRect,
      Paint()
        ..color = _completedGreen.withValues(alpha: 0.14)
        ..style = PaintingStyle.fill,
    );

    // Crisp green border
    canvas.drawRRect(
      rRect,
      Paint()
        ..color = _completedGreen.withValues(alpha: 0.72)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke,
    );

    // Small green checkmark circle in top-right corner
    final center = Offset(rect.right - 10, rect.top + 10);
    const radius = 7.5;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = _completedGreen
        ..style = PaintingStyle.fill,
    );
    final checkPath = Path()
      ..moveTo(center.dx - 3.6, center.dy + 0.2)
      ..lineTo(center.dx - 0.9, center.dy + 2.8)
      ..lineTo(center.dx + 3.8, center.dy - 2.6);
    canvas.drawPath(
      checkPath,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 1.7
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _drawUpcomingStep(Canvas canvas, Rect rect) {
    final rRect = RRect.fromRectAndRadius(rect, const Radius.circular(6));
    final path = Path()..addRRect(rRect);
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.42)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const dashWidth = 5.0;
    const dashSpace = 4.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  void _drawActiveStep(Canvas canvas, Rect rect, RRect rRect) {
    // Soft cyan outer glow
    canvas.drawRRect(
      rRect.inflate(2.0),
      Paint()
        ..color = _activeCyan.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0),
    );

    // Subtle inner highlight stroke over the input strip
    final innerStrip = Rect.fromLTRB(
      rect.left + 4,
      rect.top + rect.height * 0.42,
      rect.right - 4,
      rect.bottom - 4,
    );
    if (innerStrip.height > 4 && innerStrip.width > 8) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(innerStrip, const Radius.circular(4)),
        Paint()
          ..color = _activeCyan.withValues(alpha: 0.14)
          ..style = PaintingStyle.fill,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(innerStrip, const Radius.circular(4)),
        Paint()
          ..color = _activeCyan.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }

    // Crisp primary rounded border
    canvas.drawRRect(
      rRect,
      Paint()
        ..color = _activeCyan
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    // Corner L-bracket ticks slightly outside active rect
    final bracketPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const tickLen = 14.0;
    const pad = 4.0;
    final l = rect.left - pad;
    final t = rect.top - pad;
    final r = rect.right + pad;
    final b = rect.bottom + pad;

    // Top-left
    canvas.drawLine(Offset(l, t), Offset(l + tickLen, t), bracketPaint);
    canvas.drawLine(Offset(l, t), Offset(l, t + tickLen), bracketPaint);
    // Top-right
    canvas.drawLine(Offset(r - tickLen, t), Offset(r, t), bracketPaint);
    canvas.drawLine(Offset(r, t), Offset(r, t + tickLen), bracketPaint);
    // Bottom-left
    canvas.drawLine(Offset(l, b - tickLen), Offset(l, b), bracketPaint);
    canvas.drawLine(Offset(l, b), Offset(l + tickLen, b), bracketPaint);
    // Bottom-right
    canvas.drawLine(Offset(r - tickLen, b), Offset(r, b), bracketPaint);
    canvas.drawLine(Offset(r, b - tickLen), Offset(r, b), bracketPaint);
  }

  void _drawFloatingBadge(Canvas canvas, Rect activeRect, Size canvasSize) {
    final badgeText = GuidedFormStrings.get('fill_this_section', language);
    final textPainter = TextPainter(
      text: TextSpan(
        text: badgeText,
        style: const TextStyle(
          color: _activeDeepTeal,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
      maxLines: 1,
    )..layout();

    const iconSpace = 15.0;
    const hPad = 10.0;
    const vPad = 4.5;
    final badgeWidth = textPainter.width + iconSpace + hPad * 2;
    final badgeHeight = textPainter.height + vPad * 2;

    // Anchor above the top-right edge of the active box, clamped inside viewport.
    final preferredLeft = activeRect.right - badgeWidth;
    final left = preferredLeft.clamp(
      6.0,
      (canvasSize.width - badgeWidth - 6.0).clamp(6.0, double.infinity),
    );
    final aboveTop = activeRect.top - badgeHeight - 8.0;
    final top = aboveTop >= 6.0
        ? aboveTop
        : (activeRect.bottom + 8.0).clamp(
            6.0,
            (canvasSize.height - badgeHeight - 6.0).clamp(6.0, double.infinity),
          );

    final badgeRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, badgeWidth, badgeHeight),
      const Radius.circular(20),
    );

    // Drop shadow
    canvas.drawRRect(
      badgeRect.shift(const Offset(0, 2)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Fill & border
    canvas.drawRRect(badgeRect, Paint()..color = _badgeBg);
    canvas.drawRRect(
      badgeRect,
      Paint()
        ..color = _activeCyan
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Small pencil dot icon
    final iconCenter = Offset(left + hPad + 5, top + badgeHeight / 2);
    canvas.drawLine(
      Offset(iconCenter.dx - 3.5, iconCenter.dy + 3.5),
      Offset(iconCenter.dx + 3.5, iconCenter.dy - 3.5),
      Paint()
        ..color = _activeDeepTeal
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(iconCenter.dx - 3.8, iconCenter.dy + 3.8),
      1.0,
      Paint()..color = const Color(0xFFF59E0B),
    );

    textPainter.paint(canvas, Offset(left + hPad + iconSpace, top + vPad));
  }

  @override
  bool shouldRepaint(covariant FormOverlayPainter oldDelegate) {
    return oldDelegate.currentStepIndex != currentStepIndex ||
        oldDelegate.animatedActiveRect != animatedActiveRect ||
        oldDelegate.imageRect != imageRect ||
        oldDelegate.language != language ||
        oldDelegate.showBadge != showBadge ||
        oldDelegate.steps != steps;
  }
}
