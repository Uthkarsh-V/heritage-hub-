import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/heritage_theme.dart';

/// Subtle traditional rangoli & lotus motif backdrop that keeps UI airy and uncluttered.
class HeritagePatternBackdrop extends StatelessWidget {
  const HeritagePatternBackdrop({
    super.key,
    required this.child,
    this.opacity = 0.045,
  });

  final Widget child;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _MandalaPatternPainter(
                color: HeritageColors.deepMaroon.withValues(alpha: opacity),
                goldColor: HeritageColors.gold.withValues(alpha: opacity * 1.4),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _MandalaPatternPainter extends CustomPainter {
  _MandalaPatternPainter({required this.color, required this.goldColor});

  final Color color;
  final Color goldColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final goldPaint = Paint()
      ..color = goldColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    _drawMandala(canvas, Offset(size.width * 0.92, size.height * 0.08), 115, paint, goldPaint);
    _drawMandala(canvas, Offset(size.width * 0.08, size.height * 0.86), 98, paint, goldPaint);
  }

  void _drawMandala(
    Canvas canvas,
    Offset center,
    double radius,
    Paint maroon,
    Paint gold,
  ) {
    canvas.drawCircle(center, radius, maroon);
    canvas.drawCircle(center, radius * 0.72, gold);
    canvas.drawCircle(center, radius * 0.42, maroon);

    const petals = 12;
    for (int i = 0; i < petals; i++) {
      final angle = (2 * math.pi / petals) * i;
      final p1 = Offset(
        center.dx + math.cos(angle) * radius * 0.42,
        center.dy + math.sin(angle) * radius * 0.42,
      );
      final p2 = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      canvas.drawLine(p1, p2, i.isEven ? gold : maroon);
    }
  }

  @override
  bool shouldRepaint(covariant _MandalaPatternPainter oldDelegate) => false;
}

/// Gold scalloped temple border divider.
class TempleDivider extends StatelessWidget {
  const TempleDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  HeritageColors.gold.withValues(alpha: 0.55),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Icon(
            Icons.auto_awesome,
            size: 14,
            color: HeritageColors.gold.withValues(alpha: 0.85),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  HeritageColors.gold.withValues(alpha: 0.55),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Smooth entrance animation for editorial cards.
class HeritageFadeSlide extends StatelessWidget {
  const HeritageFadeSlide({
    super.key,
    required this.child,
    this.delayMs = 0,
  });

  final Widget child;
  final int delayMs;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, childWidget) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 14),
            child: childWidget,
          ),
        );
      },
      child: child,
    );
  }
}

/// BookMyShow-inspired perforated cultural ticket card with semicircular side notches.
class TicketCardClipper extends CustomClipper<Path> {
  TicketCardClipper({this.notchRadius = 11});
  final double notchRadius;

  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.55 - notchRadius)
      ..arcToPoint(
        Offset(size.width, size.height * 0.55 + notchRadius),
        radius: Radius.circular(notchRadius),
        clockwise: false,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..lineTo(0, size.height * 0.55 + notchRadius)
      ..arcToPoint(
        Offset(0, size.height * 0.55 - notchRadius),
        radius: Radius.circular(notchRadius),
        clockwise: false,
      )
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant TicketCardClipper oldClipper) =>
      oldClipper.notchRadius != notchRadius;
}

/// Resilient cultural visual container with layered temple/palace silhouette artwork
/// and zari-gold accents when network images are offline or loading.
class HeritageArtworkImage extends StatelessWidget {
  const HeritageArtworkImage({
    super.key,
    required this.imageUrl,
    required this.fallbackIcon,
    required this.accentColor,
    this.title,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
  });

  final String? imageUrl;
  final IconData fallbackIcon;
  final Color accentColor;
  final String? title;
  final BoxFit fit;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    Widget fallback() {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              accentColor,
              HeritageColors.royalMaroon,
              const Color(0xFF2B0810),
            ],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _TempleSilhouettePainter(
                  gold: HeritageColors.antiqueGold.withValues(alpha: 0.16),
                ),
              ),
            ),
            Positioned(
              right: -18,
              bottom: -18,
              child: Icon(
                fallbackIcon,
                size: 108,
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: HeritageColors.antiqueGold.withValues(alpha: 0.65),
                        width: 1.4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: HeritageColors.gold.withValues(alpha: 0.25),
                          blurRadius: 14,
                        ),
                      ],
                    ),
                    child: Icon(fallbackIcon, color: HeritageColors.antiqueGold, size: 26),
                  ),
                  if (title != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      title!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: (imageUrl == null || imageUrl!.isEmpty)
          ? fallback()
          : Image.network(
              imageUrl!,
              fit: fit,
              errorBuilder: (_, __, ___) => fallback(),
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return fallback();
              },
            ),
    );
  }
}

class _TempleSilhouettePainter extends CustomPainter {
  _TempleSilhouettePainter({required this.gold});
  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    // Subtle concentric arches & zari border lines
    final rect = Rect.fromLTWH(8, 8, size.width - 16, size.height - 16);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(12)),
      p,
    );
    canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.25), 34, p);
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.78), 46, p);
  }

  @override
  bool shouldRepaint(covariant _TempleSilhouettePainter oldDelegate) => false;
}
