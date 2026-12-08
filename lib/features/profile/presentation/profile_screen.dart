import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/heritage_theme.dart';
import '../../../core/widgets/heritage_patterns.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../friends/presentation/squads_screen.dart';
import '../../leaderboard/presentation/leaderboard_screen.dart';
import '../../photos/presentation/photos_controller.dart';
import '../../unique/presentation/unique_features_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final photos = ref.watch(photosControllerProvider).photos;
    final vouchers = ref.watch(vouchersProvider);
    final squads = ref.watch(squadsProvider);

    final name = user?.name ?? 'Kavya Gowda';
    final handle = user?.handle ?? '@kavya_mysuru';
    final district = user?.district ?? 'Mysuru';
    final points = user?.points ?? 1420;
    final stamps = user?.passportStamps ?? 11;
    final badges = user?.badges ?? const ['Gold Reel Creator', 'Heritage Explorer'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Passport'),
        actions: [
          IconButton(
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 32,
                        backgroundColor: HeritageColors.deepMaroon,
                        child: Icon(Icons.person, size: 32, color: HeritageColors.antiqueGold),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: Theme.of(context).textTheme.titleLarge),
                            Text('$handle • $district'),
                            const SizedBox(height: 6),
                            Text(
                              '$points pts • $stamps Passport Stamps',
                              style: const TextStyle(
                                color: HeritageColors.saffron,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: badges
                        .map((b) => Chip(
                              avatar: const Icon(Icons.workspace_premium,
                                  size: 16, color: HeritageColors.gold),
                              label: Text(b),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Quick Links: Passport/AR, Squads, Vouchers
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const UniqueFeaturesScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Passport & AR'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const SquadsScreen()),
                  ),
                  icon: const Icon(Icons.groups),
                  label: Text('Squads (${squads.length})'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Voucher Wallet summary
          Card(
            child: ListTile(
              leading: const Icon(Icons.confirmation_number, color: HeritageColors.saffron),
              title: Text('Voucher Wallet (${vouchers.where((v) => !v.isRedeemed).length} Active)'),
              subtitle: Text(vouchers.first.title),
            ),
          ),
          const SizedBox(height: 16),

          Text('Best Heritage Grid', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
            ),
            itemCount: photos.take(9).length,
            itemBuilder: (_, i) {
              final p = photos[i];
              return HeritageArtworkImage(
                imageUrl: p.imageUrl,
                fallbackIcon: Icons.photo,
                accentColor: HeritageColors.deepMaroon,
                title: p.title,
                borderRadius: BorderRadius.circular(10),
              );
            },
          ),
        ],
      ),
    );
  }
}
