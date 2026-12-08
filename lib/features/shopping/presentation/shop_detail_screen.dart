import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/heritage_theme.dart';
import '../../../data/models/cultural_models.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../bot/presentation/hub_mitra_screen.dart';

final shopsProvider = StateProvider<List<ArtisanShop>>((ref) {
  return ref.read(heritageRepositoryProvider).getShops();
});

class ShopDetailScreen extends ConsumerWidget {
  const ShopDetailScreen({super.key, required this.shopId});

  final String shopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shops = ref.watch(shopsProvider);
    final shop = shops.firstWhere((s) => s.id == shopId);

    return Scaffold(
      appBar: AppBar(title: Text(shop.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [HeritageColors.royalMaroon, HeritageColors.saffron],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Chip(
                      backgroundColor: Colors.white,
                      label: Text(shop.category,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    const Spacer(),
                    if (shop.acceptsVoucher)
                      const Chip(
                        backgroundColor: HeritageColors.templeGreen,
                        label: Text(
                          'Voucher Accepted',
                          style: TextStyle(color: Colors.white, fontSize: 11),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  shop.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${shop.address} • ${shop.distanceKm} km away',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 6),
                Text(
                  '★ ${shop.rating} • ${shop.timings} • ${shop.priceRange}',
                  style: const TextStyle(
                    color: HeritageColors.antiqueGold,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Action Row: Directions, Call, WhatsApp, Ask Bot to Bargain
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Opening Google Maps directions to ${shop.name} (${shop.latitude}, ${shop.longitude})',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.directions_outlined),
                label: const Text('Get Directions'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Calling ${shop.phone}...')),
                  );
                },
                icon: const Icon(Icons.call_outlined),
                label: const Text('Call'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Opening WhatsApp chat with ${shop.name}...')),
                  );
                },
                icon: const Icon(Icons.chat_outlined),
                label: const Text('WhatsApp'),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: HeritageColors.saffron),
                onPressed: () {
                  final samplePrice =
                      shop.products.isNotEmpty ? shop.products.first.priceInr : 2000;
                  final sampleName =
                      shop.products.isNotEmpty ? shop.products.first.name : shop.category;
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => HubMitraScreen(
                        initialTab: 2, // Bargain Coach tab
                        initialBargainPrompt:
                            'This $sampleName at ${shop.name} is ₹$samplePrice, I want it for ₹${(samplePrice * 0.78).round()}',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Ask Bot to Bargain'),
              ),
            ],
          ),
          const SizedBox(height: 18),

          Text('Products & Reserve for Pickup',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          ...shop.products.map(
            (prod) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(prod.name,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          const SizedBox(height: 4),
                          Text(prod.description,
                              style: Theme.of(context).textTheme.bodyMedium),
                          const SizedBox(height: 6),
                          Text(
                            '₹${prod.priceInr} • Stock: ${prod.stock} left',
                            style: const TextStyle(
                              color: HeritageColors.deepMaroon,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: prod.stock <= 0
                          ? null
                          : () {
                              ref.read(shopsProvider.notifier).state = shops.map((s) {
                                if (s.id != shop.id) return s;
                                return s.copyWith(
                                  products: s.products.map((p) {
                                    if (p.id != prod.id) return p;
                                    return p.copyWith(stock: p.stock - 1);
                                  }).toList(),
                                );
                              }).toList();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Reserved "${prod.name}" for pickup! Pay at ${shop.name}.',
                                  ),
                                ),
                              );
                            },
                      child: const Text('Reserve'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
