import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/heritage_theme.dart';
import '../../../core/widgets/india_map_widget.dart';
import '../../../data/models/cultural_models.dart';
import '../../auth/presentation/auth_controller.dart';
import 'shop_detail_screen.dart';

class BazaarScreen extends ConsumerStatefulWidget {
  const BazaarScreen({super.key});

  @override
  ConsumerState<BazaarScreen> createState() => _BazaarScreenState();
}

class _BazaarScreenState extends ConsumerState<BazaarScreen> {
  String _search = '';
  String _selectedFilter = 'Near Me';
  String? _selectedShopId;
  bool _showTrailRoute = false;
  bool _showIndiaMap = true;
  String _selectedIndiaPinId = 'mysuru';

  static const _filters = [
    'Near Me',
    'Open Now',
    'Art',
    'Textile',
    'Food',
    'Souvenir',
    'Price: Low-High',
    'Top Rated',
  ];

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final shops = ref.watch(shopsProvider);
    final isOfflineSaved = ref.watch(offlineModeProvider);

    var filtered = shops.where((shop) {
      if (_search.trim().isNotEmpty) {
        final q = _search.toLowerCase();
        final match = shop.name.toLowerCase().contains(q) ||
            shop.district.toLowerCase().contains(q) ||
            shop.specialties.any((sp) => sp.toLowerCase().contains(q));
        if (!match) return false;
      }
      if (_selectedFilter == 'Open Now') return shop.isOpenNow;
      if (['Art', 'Textile', 'Food', 'Souvenir'].contains(_selectedFilter)) {
        return shop.category == _selectedFilter;
      }
      return true;
    }).toList();

    if (_selectedFilter == 'Price: Low-High') {
      filtered.sort((a, b) => a.minPriceInr.compareTo(b.minPriceInr));
    } else if (_selectedFilter == 'Top Rated') {
      filtered.sort((a, b) => b.rating.compareTo(a.rating));
    } else {
      filtered.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    }

    final selectedShop = filtered.isEmpty
        ? null
        : filtered.firstWhere(
            (sh) => sh.id == _selectedShopId,
            orElse: () => filtered.first,
          );

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('tab_bazaar')),
        actions: [
          IconButton(
            tooltip: 'Offline Map Cache',
            onPressed: () {
              ref.read(offlineModeProvider.notifier).state = !isOfflineSaved;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    !isOfflineSaved
                        ? 'Bazaar map area saved offline for low-network jathras!'
                        : 'Offline Bazaar map cache disabled.',
                  ),
                ),
              );
            },
            icon: Icon(
              isOfflineSaved ? Icons.offline_pin : Icons.offline_pin_outlined,
              color: isOfflineSaved ? HeritageColors.templeGreen : HeritageColors.deepMaroon,
            ),
          ),
          IconButton(
            tooltip: 'List Product (Seller)',
            onPressed: () => _openSellerListingDialog(context, shops),
            icon: const Icon(Icons.add_business_outlined, color: HeritageColors.deepMaroon),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar + Heritage Shopping Trail chip
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v),
                    decoration: const InputDecoration(
                      hintText: 'Search Mysore silk, handicrafts, sweets...',
                      prefixIcon: Icon(Icons.search),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Silk Trail'),
                  selected: _showTrailRoute,
                  onSelected: (v) => setState(() => _showTrailRoute = v),
                ),
              ],
            ),
          ),

          // Map Mode Switcher: India Map vs Local Street Bazaar Map
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, icon: Icon(Icons.public, size: 16), label: Text('India Map')),
                ButtonSegment(value: false, icon: Icon(Icons.map_outlined, size: 16), label: Text('Local Street')),
              ],
              selected: {_showIndiaMap},
              onSelectionChanged: (v) => setState(() => _showIndiaMap = v.first),
            ),
          ),

          // Live Interactive Map Top Panel
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _showIndiaMap
                ? IndiaMapWidget(
                    height: 215,
                    pins: IndiaMapWidget.defaultCulturalPins,
                    selectedPinId: _selectedIndiaPinId,
                    showSilkTrail: _showTrailRoute,
                    onPinTap: (pin) {
                      setState(() {
                        _selectedIndiaPinId = pin.id;
                        _search = pin.district == 'Hampi (Vijayanagara)'
                            ? ''
                            : (shops.any((s) => s.district == pin.district)
                                ? pin.district
                                : '');
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${pin.label}: ${pin.subtitle}')),
                      );
                    },
                  )
                : Container(
              height: 205,
              decoration: BoxDecoration(
                color: const Color(0xFFF3E6CE),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: HeritageColors.gold, width: 1.3),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(19),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _BazaarMapPainter(showTrail: _showTrailRoute),
                      ),
                    ),
                    // Pin Legend
                    Positioned(
                      top: 8,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          isOfflineSaved
                              ? 'Offline Bazaar Map Ready'
                              : 'Live Bazaar Map • Tap a pin',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: HeritageColors.deepMaroon,
                          ),
                        ),
                      ),
                    ),
                    // Colored Pins
                    ...List.generate(filtered.length, (i) {
                      final sh = filtered[i];
                      final pinOffsets = [
                        const Offset(55, 65),
                        const Offset(145, 110),
                        const Offset(235, 58),
                        const Offset(270, 128),
                      ];
                      final pos = pinOffsets[i % pinOffsets.length];
                      final color = _pinColor(sh.category);
                      final isSelected = selectedShop?.id == sh.id;
                      return Positioned(
                        left: pos.dx,
                        top: pos.dy,
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedShopId = sh.id),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                                decoration: BoxDecoration(
                                  color: color,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSelected
                                        ? HeritageColors.antiqueGold
                                        : Colors.white,
                                    width: isSelected ? 2.4 : 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.2),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.store, size: 12, color: Colors.white),
                                    const SizedBox(width: 3),
                                    Text(
                                      sh.category,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    if (sh.acceptsVoucher) ...[
                                      const SizedBox(width: 3),
                                      const Icon(Icons.confirmation_number,
                                          size: 11, color: HeritageColors.antiqueGold),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Filter Chips
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: _filters.map((f) {
                final active = f == _selectedFilter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      f,
                      style: TextStyle(
                        fontSize: 12,
                        color: active ? Colors.white : HeritageColors.charcoal,
                      ),
                    ),
                    selected: active,
                    selectedColor: HeritageColors.deepMaroon,
                    onSelected: (_) => setState(() => _selectedFilter = f),
                  ),
                );
              }).toList(),
            ),
          ),

          // Shop Cards List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final shop = filtered[i];
                final isHighlighted = selectedShop?.id == shop.id;
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isHighlighted
                          ? HeritageColors.saffron
                          : HeritageColors.gold.withValues(alpha: 0.25),
                      width: isHighlighted ? 2 : 1,
                    ),
                  ),
                  margin: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ShopDetailScreen(shopId: shop.id),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: _pinColor(shop.category),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  shop.category,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (shop.acceptsVoucher)
                                const Text(
                                  'Voucher Accepted Here',
                                  style: TextStyle(
                                    color: HeritageColors.templeGreen,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                  ),
                                ),
                              const Spacer(),
                              const Icon(Icons.star, size: 15, color: HeritageColors.gold),
                              Text(' ${shop.rating}',
                                  style: const TextStyle(fontWeight: FontWeight.w700)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(shop.name, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 3),
                          Text(
                            '${shop.address} • ${shop.distanceKm} km • ${shop.timings}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(
                                shop.priceRange,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: HeritageColors.deepMaroon,
                                ),
                              ),
                              const Spacer(),
                              const Text(
                                'View Products & Bargain →',
                                style: TextStyle(
                                  color: HeritageColors.saffron,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _pinColor(String category) {
    switch (category) {
      case 'Art':
        return HeritageColors.gold;
      case 'Food':
        return HeritageColors.saffron;
      case 'Textile':
        return HeritageColors.deepMaroon;
      default:
        return HeritageColors.templeGreen;
    }
  }

  Future<void> _openSellerListingDialog(
    BuildContext context,
    List<ArtisanShop> shops,
  ) async {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '750');
    final stockCtrl = TextEditingController(text: '10');
    String targetShopId = shops.first.id;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Seller: Add Product'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: targetShopId,
              items: shops
                  .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
                  .toList(),
              onChanged: (v) {
                if (v != null) targetShopId = v;
              },
            ),
            const SizedBox(height: 8),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Product Name'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Price (INR)'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: stockCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stock'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              final newProd = ShopProduct(
                id: 'sp_${DateTime.now().millisecondsSinceEpoch}',
                name: nameCtrl.text.trim(),
                priceInr: int.tryParse(priceCtrl.text) ?? 500,
                stock: int.tryParse(stockCtrl.text) ?? 5,
                description: 'Freshly listed by local Karnataka artisan.',
              );
              ref.read(shopsProvider.notifier).state = shops.map((s) {
                if (s.id != targetShopId) return s;
                return s.copyWith(products: [newProd, ...s.products]);
              }).toList();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Product listed in Bazaar!')),
              );
            },
            child: const Text('List Item'),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    priceCtrl.dispose();
    stockCtrl.dispose();
  }
}

class _BazaarMapPainter extends CustomPainter {
  _BazaarMapPainter({required this.showTrail});
  final bool showTrail;

  @override
  void paint(Canvas canvas, Size size) {
    final park = Paint()..color = const Color(0xFFD7E5C4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.08, size.height * 0.56, 78, 52),
        const Radius.circular(12),
      ),
      park,
    );

    final river = Paint()
      ..color = const Color(0xFFB5D8E6)
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final riverPath = Path()
      ..moveTo(0, size.height * 0.16)
      ..quadraticBezierTo(size.width * 0.45, size.height * 0.04, size.width, size.height * 0.24);
    canvas.drawPath(riverPath, river);

    final road = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 7
      ..style = PaintingStyle.stroke;

    final grid = Paint()
      ..color = const Color(0xFFD9C7A8)
      ..strokeWidth = 1;

    for (double x = 30; x < size.width; x += 45) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 30; y < size.height; y += 45) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    // Cultural bazaar streets & Palace roundabout
    canvas.drawLine(Offset(0, size.height * 0.48), Offset(size.width, size.height * 0.48), road);
    canvas.drawLine(Offset(size.width * 0.44, 0), Offset(size.width * 0.5, size.height), road);
    canvas.drawCircle(Offset(size.width * 0.47, size.height * 0.48), 16, road);

    // User GPS Blue-Gold Beacon
    final gpsCenter = Offset(size.width * 0.47, size.height * 0.48);
    canvas.drawCircle(
      gpsCenter,
      11,
      Paint()..color = const Color(0xFF1E88E5).withValues(alpha: 0.25),
    );
    canvas.drawCircle(gpsCenter, 5.5, Paint()..color = const Color(0xFF1565C0));

    if (showTrail) {
      final trailPaint = Paint()
        ..color = HeritageColors.deepMaroon
        ..strokeWidth = 3.2
        ..style = PaintingStyle.stroke;
      final path = Path()
        ..moveTo(75, 80)
        ..lineTo(165, 125)
        ..lineTo(255, 72)
        ..lineTo(290, 140);
      canvas.drawPath(path, trailPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BazaarMapPainter oldDelegate) =>
      oldDelegate.showTrail != showTrail;
}
