import 'package:flutter/material.dart';
import '../theme/heritage_theme.dart';

class IndiaMapPin {
  const IndiaMapPin({
    required this.id,
    required this.label,
    required this.district,
    required this.nx,
    required this.ny,
    required this.color,
    this.subtitle = '',
  });

  final String id;
  final String label;
  final String district;
  final double nx; // 0..100 normalized X
  final double ny; // 0..110 normalized Y
  final Color color;
  final String subtitle;
}

class IndiaMapWidget extends StatelessWidget {
  const IndiaMapWidget({
    super.key,
    required this.pins,
    required this.selectedPinId,
    required this.onPinTap,
    this.height = 240,
    this.showSilkTrail = false,
  });

  final List<IndiaMapPin> pins;
  final String? selectedPinId;
  final ValueChanged<IndiaMapPin> onPinTap;
  final double height;
  final bool showSilkTrail;

  static const List<IndiaMapPin> defaultCulturalPins = [
    IndiaMapPin(
      id: 'mysuru',
      label: 'Mysuru',
      district: 'Mysuru',
      nx: 34,
      ny: 83,
      color: HeritageColors.deepMaroon,
      subtitle: 'Silk, Sandalwood & Dasara',
    ),
    IndiaMapPin(
      id: 'bengaluru',
      label: 'Bengaluru',
      district: 'Bengaluru',
      nx: 40,
      ny: 80,
      color: HeritageColors.templeGreen,
      subtitle: 'Karaga & Brass Bazaar',
    ),
    IndiaMapPin(
      id: 'mangaluru',
      label: 'Mangaluru',
      district: 'Mangaluru',
      nx: 29,
      ny: 80,
      color: HeritageColors.saffron,
      subtitle: 'Yakshagana & Karavali Food',
    ),
    IndiaMapPin(
      id: 'hampi',
      label: 'Hampi',
      district: 'Hampi (Vijayanagara)',
      nx: 35,
      ny: 71,
      color: HeritageColors.gold,
      subtitle: 'Vijayanagara Stone Chariot',
    ),
    IndiaMapPin(
      id: 'jaipur',
      label: 'Jaipur',
      district: 'Jaipur',
      nx: 29,
      ny: 31,
      color: HeritageColors.saffron,
      subtitle: 'Block Print & Heritage Crafts',
    ),
    IndiaMapPin(
      id: 'pune',
      label: 'Pune',
      district: 'Pune',
      nx: 28,
      ny: 61,
      color: HeritageColors.deepMaroon,
      subtitle: 'Paithani & Deccan Heritage',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF6ECDA), Color(0xFFEDD9B8)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: HeritageColors.gold, width: 1.3),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          // Keep aspect ratio centered inside the map container
          final mapSize = h * 0.92;
          final offsetX = (w - mapSize * 0.9) / 2;
          final offsetY = (h - mapSize) / 2;

          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _IndiaOutlinePainter(
                    offsetX: offsetX,
                    offsetY: offsetY,
                    scaleX: (mapSize * 0.9) / 100,
                    scaleY: mapSize / 110,
                    showTrail: showSilkTrail,
                  ),
                ),
              ),
              const Positioned(
                top: 10,
                left: 12,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white70,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Text(
                      'India Cultural Map • Tap a hub',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: HeritageColors.deepMaroon,
                      ),
                    ),
                  ),
                ),
              ),
              ...pins.map((pin) {
                final px = offsetX + pin.nx * ((mapSize * 0.9) / 100);
                final py = offsetY + pin.ny * (mapSize / 110);
                final selected = pin.id == selectedPinId;
                return Positioned(
                  left: px - 14,
                  top: py - 14,
                  child: GestureDetector(
                    onTap: () => onPinTap(pin),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: pin.color,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected ? HeritageColors.antiqueGold : Colors.white,
                              width: selected ? 2.2 : 1.3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.25),
                                blurRadius: 5,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.location_on, size: 10, color: Colors.white),
                              const SizedBox(width: 2),
                              Text(
                                pin.label,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _IndiaOutlinePainter extends CustomPainter {
  _IndiaOutlinePainter({
    required this.offsetX,
    required this.offsetY,
    required this.scaleX,
    required this.scaleY,
    required this.showTrail,
  });

  final double offsetX;
  final double offsetY;
  final double scaleX;
  final double scaleY;
  final bool showTrail;

  Offset _pt(double x, double y) => Offset(offsetX + x * scaleX, offsetY + y * scaleY);

  @override
  void paint(Canvas canvas, Size size) {
    final indiaPts = <Offset>[
      _pt(40, 4),
      _pt(46, 2),
      _pt(52, 6),
      _pt(49, 13),
      _pt(54, 17),
      _pt(58, 22),
      _pt(67, 25),
      _pt(72, 22),
      _pt(75, 25),
      _pt(82, 24),
      _pt(90, 19),
      _pt(95, 22),
      _pt(91, 29),
      _pt(87, 36),
      _pt(84, 34),
      _pt(82, 41),
      _pt(79, 36),
      _pt(76, 33),
      _pt(72, 34),
      _pt(71, 41),
      _pt(67, 46),
      _pt(63, 52),
      _pt(57, 60),
      _pt(51, 69),
      _pt(48, 78),
      _pt(47, 88),
      _pt(43, 97),
      _pt(39, 104),
      _pt(35, 96),
      _pt(33, 86),
      _pt(30, 77),
      _pt(27, 68),
      _pt(26, 58),
      _pt(25, 48),
      _pt(21, 47),
      _pt(15, 48),
      _pt(11, 43),
      _pt(16, 38),
      _pt(12, 35),
      _pt(18, 33),
      _pt(22, 27),
      _pt(28, 20),
      _pt(32, 14),
      _pt(35, 9),
    ];

    final indiaPath = Path()..addPolygon(indiaPts, true);

    canvas.drawPath(
      indiaPath,
      Paint()..color = const Color(0xFFFFFBF2),
    );
    canvas.drawPath(
      indiaPath,
      Paint()
        ..color = HeritageColors.deepMaroon.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Highlight Karnataka focus state
    final karnatakaPath = Path()
      ..addPolygon([
        _pt(31, 67),
        _pt(39, 68),
        _pt(41, 79),
        _pt(36, 86),
        _pt(31, 84),
        _pt(29, 75),
      ], true);

    canvas.drawPath(
      karnatakaPath,
      Paint()..color = HeritageColors.saffron.withValues(alpha: 0.25),
    );
    canvas.drawPath(
      karnatakaPath,
      Paint()
        ..color = HeritageColors.saffron
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    if (showTrail) {
      final trail = Path()
        ..moveTo(_pt(35, 71).dx, _pt(35, 71).dy)
        ..lineTo(_pt(40, 80).dx, _pt(40, 80).dy)
        ..lineTo(_pt(34, 83).dx, _pt(34, 83).dy)
        ..lineTo(_pt(29, 80).dx, _pt(29, 80).dy);
      canvas.drawPath(
        trail,
        Paint()
          ..color = HeritageColors.deepMaroon
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _IndiaOutlinePainter oldDelegate) =>
      oldDelegate.showTrail != showTrail;
}
