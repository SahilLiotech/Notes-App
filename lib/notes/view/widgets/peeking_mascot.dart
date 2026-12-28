import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Shared scalloped circular mascot widget used on both the splash screen and
/// peeking above the home search bar.
class MascotCharacter extends StatelessWidget {
  final double size;
  final double blinkOpenness;
  final Offset pupilOffset;
  final bool showSmile;
  final int scallops;

  const MascotCharacter({
    super.key,
    required this.size,
    this.blinkOpenness = 1.0,
    this.pupilOffset = const Offset(0.8, -1.2),
    this.showSmile = true,
    this.scallops = 22,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _MascotPainter(blinkOpenness: blinkOpenness, pupilOffset: pupilOffset, showSmile: showSmile, scallops: scallops),
    );
  }
}

/// Peeking mascot sitting behind the search bar with smooth entrance,
/// idle glance, natural blinking, and tap bounce.
class PeekingMascot extends StatefulWidget {
  final bool isSearching;
  final bool skipEntryAnimation;

  const PeekingMascot({super.key, this.isSearching = false, this.skipEntryAnimation = false});

  @override
  State<PeekingMascot> createState() => _PeekingMascotState();
}

class _PeekingMascotState extends State<PeekingMascot> with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final AnimationController _idleController;
  late final AnimationController _blinkController;
  late final AnimationController _bounceController;
  late final AnimationController _lookController;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(vsync: this, duration: const Duration(milliseconds: 650), value: widget.skipEntryAnimation ? 1.0 : 0.0);
    if (!widget.skipEntryAnimation) {
      _entryController.forward();
    }

    _idleController = AnimationController(vsync: this, duration: const Duration(milliseconds: 4200))..repeat(reverse: true);

    _blinkController = AnimationController(vsync: this, duration: const Duration(milliseconds: 3800))..repeat();

    _bounceController = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));

    _lookController = AnimationController(vsync: this, duration: const Duration(milliseconds: 220), value: widget.isSearching ? 1.0 : 0.0);
  }

  @override
  void didUpdateWidget(covariant PeekingMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isSearching != widget.isSearching) {
      if (widget.isSearching) {
        _lookController.forward();
      } else {
        _lookController.reverse();
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _entryController.value = 1.0;
      _idleController.stop();
      _blinkController.stop();
      _lookController.value = widget.isSearching ? 1.0 : 0.0;
    }
  }

  @override
  void dispose() {
    _entryController.dispose();
    _idleController.dispose();
    _blinkController.dispose();
    _bounceController.dispose();
    _lookController.dispose();
    super.dispose();
  }

  void _triggerBounce() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _bounceController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _triggerBounce,
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        label: 'Notes mascot',
        button: true,
        child: SizedBox(
          width: 98,
          height: 46,
          child: ClipRect(
            child: AnimatedBuilder(
              animation: Listenable.merge([_entryController, _idleController, _blinkController, _bounceController, _lookController]),
              builder: (context, _) {
                final entry = Curves.easeOutBack.transform(_entryController.value);
                final floatY = math.sin(_idleController.value * math.pi * 2) * 1.4;
                final idleLookX = math.sin(_idleController.value * math.pi) * 1.6 - 0.8;
                final bounceY = -math.sin(_bounceController.value * math.pi) * 4.5;

                // Quick natural blink during the final 7% of each 3.8s cycle.
                final t = _blinkController.value;
                final blinkOpenness = t > 0.93 ? (1.0 - math.sin(((t - 0.93) / 0.07) * math.pi)).clamp(0.08, 1.0) : 1.0;

                final lookProgress = Curves.easeInOutCubic.transform(_lookController.value);
                final pupilOffset = Offset.lerp(Offset(idleLookX, -1.2), const Offset(0.0, 2.8), lookProgress)!;

                final dy = ((1.0 - entry) * 40.0) + floatY + bounceY;

                return Transform.translate(
                  offset: Offset(0, dy),
                  child: OverflowBox(
                    maxHeight: 98,
                    maxWidth: 98,
                    alignment: Alignment.topCenter,
                    child: MascotCharacter(size: 98, blinkOpenness: blinkOpenness, pupilOffset: pupilOffset),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _MascotPainter extends CustomPainter {
  final double blinkOpenness;
  final Offset pupilOffset;
  final bool showSmile;
  final int scallops;

  const _MascotPainter({required this.blinkOpenness, required this.pupilOffset, required this.showSmile, required this.scallops});

  static const Color _bodyColor = Color(0xFFFF6400);
  static const Color _scleraColor = Color(0xFFFFFFFF);
  static const Color _pupilColor = Color(0xFF0A0A0B);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width * 0.455;
    final bumpAmplitude = size.width * 0.026;

    // Smooth circular scalloped silhouette matching the reference character.
    final path = Path();
    const steps = 180;
    for (var i = 0; i <= steps; i++) {
      final theta = (i / steps) * math.pi * 2;
      final wave = (math.cos(theta * scallops) + 1.0) * 0.5;
      final r = baseRadius + (wave * bumpAmplitude);
      final x = center.dx + r * math.cos(theta);
      final y = center.dy + r * math.sin(theta);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    final bodyPaint =
        Paint()
          ..color = _bodyColor
          ..style = PaintingStyle.fill;
    canvas.drawPath(path, bodyPaint);

    // Close-set vertical oval eyes in upper-center of the circle.
    final eyePaint =
        Paint()
          ..color = _scleraColor
          ..style = PaintingStyle.fill;
    final pupilPaint =
        Paint()
          ..color = _pupilColor
          ..style = PaintingStyle.fill;

    final leftEyeCenter = Offset(size.width * 0.435, size.height * 0.305);
    final rightEyeCenter = Offset(size.width * 0.565, size.height * 0.305);
    final eyeWidth = size.width * 0.112;
    final eyeHeight = (size.width * 0.172) * blinkOpenness;
    final pupilRadiusX = size.width * 0.036;
    final pupilRadiusY = size.width * 0.052;

    final scaledOffset = Offset(pupilOffset.dx * (size.width / 98.0), pupilOffset.dy * (size.width / 98.0));

    for (final eyeCenter in [leftEyeCenter, rightEyeCenter]) {
      canvas.drawOval(Rect.fromCenter(center: eyeCenter, width: eyeWidth, height: eyeHeight), eyePaint);

      if (blinkOpenness > 0.35) {
        canvas.drawOval(Rect.fromCenter(center: eyeCenter + scaledOffset, width: pupilRadiusX * 2, height: pupilRadiusY * 2), pupilPaint);
      }
    }

    if (showSmile) {
      final smilePaint =
          Paint()
            ..color = _pupilColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = (size.width * 0.022).clamp(1.8, 5.0)
            ..strokeCap = StrokeCap.round;

      final smilePath =
          Path()
            ..moveTo(size.width * 0.495, size.height * 0.415)
            ..quadraticBezierTo(size.width * 0.545, size.height * 0.445, size.width * 0.585, size.height * 0.402);
      canvas.drawPath(smilePath, smilePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MascotPainter oldDelegate) {
    return oldDelegate.blinkOpenness != blinkOpenness ||
        oldDelegate.pupilOffset != pupilOffset ||
        oldDelegate.showSmile != showSmile ||
        oldDelegate.scallops != scallops;
  }
}
