import 'dart:math' as math;

import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notes_app/notes/view/screens/notes_home_screen.dart';
import 'package:notes_app/notes/view/widgets/peeking_mascot.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _splashDone = false;

  static const String _line1 = 'Jot things down.';
  static const String _line2 = 'without switching apps.';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 3500));

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _splashDone = true);
      }
    });

    _controller.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) && !_splashDone) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _splashDone = true);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final size = MediaQuery.sizeOf(context);
    final safeTop = MediaQuery.paddingOf(context).top;
    final bigSize = math.min(size.width * 1.28, 560.0);
    const smallSize = 98.0;

    final handwrittenStyle = GoogleFonts.caveat(color: colorScheme.onSurfaceVariant, fontSize: 22, fontWeight: FontWeight.w500, height: 1.1);

    const homeScreen = NotesHomeScreen(key: ValueKey('main_home'), fromSplash: true);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;

        final mascotRise = CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.22, curve: Curves.easeOutCubic)).value;

        final leftTagProgress = CurvedAnimation(parent: _controller, curve: const Interval(0.18, 0.36, curve: Curves.easeOutCubic)).value;

        final rightTagProgress = CurvedAnimation(parent: _controller, curve: const Interval(0.30, 0.48, curve: Curves.easeOutCubic)).value;

        final doodleProgress = CurvedAnimation(parent: _controller, curve: const Interval(0.32, 0.50, curve: Curves.easeOut)).value;

        final writeLine1 = CurvedAnimation(parent: _controller, curve: const Interval(0.46, 0.58, curve: Curves.linear)).value;
        final writeLine2 = CurvedAnimation(parent: _controller, curve: const Interval(0.58, 0.70, curve: Curves.linear)).value;

        final visibleLine1 = _line1.substring(0, (writeLine1 * _line1.length).round().clamp(0, _line1.length));
        final visibleLine2 = _line2.substring(0, (writeLine2 * _line2.length).round().clamp(0, _line2.length));

        final exitTextOpacity = 1.0 - CurvedAnimation(parent: _controller, curve: const Interval(0.68, 0.80, curve: Curves.easeOut)).value;

        final splashOverlayOpacity = 1.0 - CurvedAnimation(parent: _controller, curve: const Interval(0.84, 1.00, curve: Curves.easeOutCubic)).value;

        final mascotUpProgress = CurvedAnimation(parent: _controller, curve: const Interval(0.70, 0.84, curve: Curves.easeInOutCubic)).value;

        final blink = (t > 0.67 && t < 0.75) ? (1.0 - math.sin(((t - 0.67) / 0.08) * math.pi)).clamp(0.08, 1.0) : 1.0;

        final lookX = t < 0.52 ? -2.2 : (t < 0.72 ? 2.2 : 0.0);
        final lookY = t < 0.72 ? -4.5 : -1.5;

        final startTop = size.height - (bigSize * 0.54) + ((1.0 - mascotRise) * (bigSize * 0.62));
        final targetTop = safeTop + 54.0;

        final currentSize = bigSize + ((smallSize - bigSize) * mascotUpProgress);
        final currentTop = startTop + ((targetTop - startTop) * mascotUpProgress);
        final currentLeft = (size.width - currentSize) / 2;

        return Stack(
          fit: StackFit.expand,
          children: [
            // Mount home once at 84% in a fixed Stack slot so it never rebuilds.
            if (t >= 0.84 || _splashDone) child!,
            if (!_splashDone && splashOverlayOpacity > 0.01)
              IgnorePointer(
                child: Opacity(
                  opacity: splashOverlayOpacity,
                  child: ColoredBox(
                    color: colorScheme.surface,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Positioned(
                          top: currentTop,
                          left: currentLeft,
                          child: MascotCharacter(size: currentSize, scallops: 24, blinkOpenness: blink, pupilOffset: Offset(lookX, lookY)),
                        ),
                        if (exitTextOpacity > 0.01)
                          Positioned(
                            top: safeTop + size.height * 0.09,
                            left: 20,
                            right: 20,
                            child: Opacity(
                              opacity: exitTextOpacity,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 26, bottom: 8),
                                      child: Opacity(
                                        opacity: doodleProgress,
                                        child: CustomPaint(size: const Size(52, 42), painter: _PenDoodlePainter(color: colorScheme.onSurfaceVariant)),
                                      ),
                                    ),
                                  ),
                                  Opacity(
                                    opacity: leftTagProgress.clamp(0.0, 1.0),
                                    child: Transform.translate(
                                      offset: Offset(-18 - ((1.0 - leftTagProgress) * (size.width * 0.55)), 0),
                                      child: Transform.rotate(
                                        angle: -0.045,
                                        child: _StickerTag(
                                          text: 'Your notes',
                                          color: const Color(0xFFF5B727),
                                          accentColor: colorScheme.onSurfaceVariant,
                                          clipOnLeft: true,
                                          dashedBottomLeft: true,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Transform.translate(
                                    offset: const Offset(0, -6),
                                    child: Opacity(
                                      opacity: rightTagProgress.clamp(0.0, 1.0),
                                      child: Transform.translate(
                                        offset: Offset(26 + ((1.0 - rightTagProgress) * (size.width * 0.55)), 0),
                                        child: Transform.rotate(
                                          angle: 0.036,
                                          child: _StickerTag(
                                            text: 'right here',
                                            color: const Color(0xFFFF6400),
                                            accentColor: colorScheme.onSurfaceVariant,
                                            clipOnLeft: false,
                                            dashedBottomRight: true,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(maxWidth: 310),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Text(visibleLine1, textAlign: TextAlign.left, style: handwrittenStyle),
                                        const SizedBox(height: 2),
                                        Text(visibleLine2, textAlign: TextAlign.right, style: handwrittenStyle),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
      child: homeScreen,
    );
  }
}

class _StickerTag extends StatelessWidget {
  final String text;
  final Color color;
  final Color accentColor;
  final bool clipOnLeft;
  final bool dashedBottomLeft;
  final bool dashedBottomRight;

  const _StickerTag({
    required this.text,
    required this.color,
    required this.accentColor,
    required this.clipOnLeft,
    this.dashedBottomLeft = false,
    this.dashedBottomRight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
          child: Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.displaySmall?.copyWith(fontSize: 38, color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: -1.1, height: 1.04),
          ),
        ),
        // Paperclip detail.
        Positioned(
          top: -8,
          left: clipOnLeft ? 10 : null,
          right: clipOnLeft ? null : 10,
          child: CustomPaint(size: const Size(14, 24), painter: _PaperclipPainter(color: accentColor)),
        ),
        if (dashedBottomLeft)
          Positioned(bottom: -7, left: 26, child: CustomPaint(size: const Size(36, 12), painter: _DashedCornerPainter(color: accentColor))),
        if (dashedBottomRight)
          Positioned(bottom: -7, right: 8, child: CustomPaint(size: const Size(36, 12), painter: _DashedCornerPainter(color: accentColor))),
      ],
    );
  }
}

class _PaperclipPainter extends CustomPainter {
  final Color color;

  const _PaperclipPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round;

    final path =
        Path()
          ..moveTo(4, 16)
          ..lineTo(4, 5)
          ..arcToPoint(const Offset(10, 5), radius: const Radius.circular(3))
          ..lineTo(10, 18)
          ..arcToPoint(const Offset(2, 18), radius: const Radius.circular(4))
          ..lineTo(2, 8);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PaperclipPainter oldDelegate) => oldDelegate.color != color;
}

class _DashedCornerPainter extends CustomPainter {
  final Color color;

  const _DashedCornerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color.withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..strokeCap = StrokeCap.round;

    for (double x = 2; x < size.width - 4; x += 7) {
      canvas.drawLine(Offset(x, size.height - 2), Offset(x + 4, size.height - 2), paint);
    }
    canvas.drawLine(Offset(size.width - 2, size.height - 2), Offset(size.width - 2, 3), paint);
  }

  @override
  bool shouldRepaint(covariant _DashedCornerPainter oldDelegate) => oldDelegate.color != color;
}

class _PenDoodlePainter extends CustomPainter {
  final Color color;

  const _PenDoodlePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color.withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.7
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

    // Minimalist tilted fountain pen + ink squiggle.
    final pen =
        Path()
          ..moveTo(14, 24)
          ..lineTo(34, 4)
          ..lineTo(40, 10)
          ..lineTo(20, 30)
          ..lineTo(11, 32)
          ..close();
    canvas.drawPath(pen, paint);

    final squiggle =
        Path()
          ..moveTo(8, 36)
          ..quadraticBezierTo(20, 30, 26, 36)
          ..quadraticBezierTo(34, 41, 46, 35);
    canvas.drawPath(squiggle, paint);
  }

  @override
  bool shouldRepaint(covariant _PenDoodlePainter oldDelegate) => oldDelegate.color != color;
}
