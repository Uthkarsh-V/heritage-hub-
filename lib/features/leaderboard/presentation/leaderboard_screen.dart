import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/heritage_theme.dart';
import '../../../data/models/cultural_models.dart';
import '../../../data/models/user_model.dart';
import '../../auth/presentation/auth_controller.dart';

final vouchersProvider = StateProvider<List<VoucherModel>>((ref) {
  return ref.read(heritageRepositoryProvider).getVouchers();
});

class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> {
  bool _isAllTime = false;
  int _categoryIndex = 0; // 0 = Reels, 1 = Photography, 2 = Attendance

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final currentUser = ref.watch(authControllerProvider).user;
    final baseUsers = ref.watch(heritageRepositoryProvider).getLeaderboardUsers();
    final vouchers = ref.watch(vouchersProvider);

    // Merge live current user points so uploads/check-ins update rank immediately
    final users = baseUsers.map((u) {
      if (currentUser != null && u.id == currentUser.id) {
        return currentUser;
      }
      return u;
    }).toList();

    if (currentUser != null && !users.any((u) => u.id == currentUser.id)) {
      users.add(currentUser);
    }

    users.sort((a, b) => _categoryScore(b).compareTo(_categoryScore(a)));

    final myRank = currentUser == null
        ? 1
        : users.indexWhere((u) => u.id == currentUser.id) + 1;
    final myPoints = currentUser?.points ?? users.first.points;
    final nextMilestone = ((myPoints ~/ 500) + 1) * 500;
    final progress = (myPoints % 500) / 500;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('tab_leaderboard')),
        actions: [
          TextButton.icon(
            onPressed: () => _openWalletSheet(context, vouchers),
            icon: const Icon(Icons.confirmation_number_outlined, color: HeritageColors.saffron),
            label: Text('Wallet (${vouchers.where((v) => !v.isRedeemed).length})'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
        children: [
          // Monthly vs All-Time (Hall of Fame)
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Monthly (Weekly Reset)')),
              ButtonSegment(value: true, label: Text('Hall of Fame (All-Time)')),
            ],
            selected: {_isAllTime},
            onSelectionChanged: (v) => setState(() => _isAllTime = v.first),
          ),
          const SizedBox(height: 12),

          // 3 Category Chips
          Row(
            children: [
              _CategoryTab(
                label: 'Best Reels',
                selected: _categoryIndex == 0,
                onTap: () => setState(() => _categoryIndex = 0),
              ),
              const SizedBox(width: 8),
              _CategoryTab(
                label: 'Best Photos',
                selected: _categoryIndex == 1,
                onTap: () => setState(() => _categoryIndex = 1),
              ),
              const SizedBox(width: 8),
              _CategoryTab(
                label: 'Attendance',
                selected: _categoryIndex == 2,
                onTap: () => setState(() => _categoryIndex = 2),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // My Rank & Progress Bar to Next Badge
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [HeritageColors.royalMaroon, HeritageColors.deepMaroon],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Your Rank: #$myRank',
                      style: const TextStyle(
                        color: HeritageColors.antiqueGold,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$myPoints pts',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress.clamp(0.05, 1.0),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: Colors.white24,
                  color: HeritageColors.antiqueGold,
                ),
                const SizedBox(height: 6),
                Text(
                  '${nextMilestone - myPoints} pts to next Heritage Badge & Bazaar Voucher',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Top 3 Podium
          Row(
            children: List.generate(3, (i) {
              if (i >= users.length) return const SizedBox.shrink();
              final u = users[i];
              final medalColor = i == 0
                  ? const Color(0xFFD49B27)
                  : i == 1
                      ? const Color(0xFF9E9E9E)
                      : const Color(0xFFB87333);
              final medalName = i == 0 ? 'Gold' : i == 1 ? 'Silver' : 'Bronze';
              return Expanded(
                child: Card(
                  margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      children: [
                        CircleAvatar(
                          backgroundColor: medalColor,
                          child: Text(
                            '#${i + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          u.name.split(' ').first,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${_categoryScore(u)} pts',
                          style: const TextStyle(
                            color: HeritageColors.deepMaroon,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '$medalName Badge',
                          style: TextStyle(fontSize: 10.5, color: medalColor),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),

          // Full Rankings List
          ...List.generate(users.length, (i) {
            final u = users[i];
            final isMe = currentUser != null && u.id == currentUser.id;
            return Card(
              color: isMe ? HeritageColors.warmIvory : null,
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      i < 3 ? HeritageColors.deepMaroon : HeritageColors.warmIvory,
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      color: i < 3 ? HeritageColors.antiqueGold : HeritageColors.deepMaroon,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                title: Text(
                  isMe ? '${u.name} (You)' : u.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${u.district} • ${u.badges.isEmpty ? 'Explorer' : u.badges.first}',
                ),
                trailing: Text(
                  '${_categoryScore(u)} pts',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: HeritageColors.deepMaroon,
                  ),
                ),
              ),
            );
          }),

          const SizedBox(height: 12),
          // Points System Guide
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('How Points Work', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  const Text(
                    '• Reel upload: +10 pts   • 1,000 reel views: +20 pts\n'
                    '• Photo upload: +10 pts  • Photo contest win: +100 pts\n'
                    '• Event check-in: +50 pts • Bring a friend: +30 pts',
                    style: TextStyle(height: 1.5, fontSize: 12.5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  int _categoryScore(AppUser u) {
    final multiplier = _isAllTime ? 3 : 1;
    switch (_categoryIndex) {
      case 0:
        return u.points * multiplier;
      case 1:
        return (u.points * 0.85 + u.passportStamps * 25).round() * multiplier;
      default:
        return (u.passportStamps * 80 + u.points * 0.4).round() * multiplier;
    }
  }

  Future<void> _openWalletSheet(
    BuildContext context,
    List<VoucherModel> vouchers,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final currentVouchers = ref.watch(vouchersProvider);
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            child: SizedBox(
              height: 430,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Voucher Wallet', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  const Text(
                    'Earned from Leaderboard badges & Heritage Passport stamps',
                    style: TextStyle(fontSize: 12, color: HeritageColors.mutedUmber),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      itemCount: currentVouchers.length,
                      itemBuilder: (_, i) {
                        final v = currentVouchers[i];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: HeritageColors.warmIvory,
                              child: const Icon(Icons.qr_code_2, color: HeritageColors.deepMaroon),
                            ),
                            title: Text(v.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text(
                              '${v.partnerShop}\nCode: ${v.qrCode} • Exp: ${v.expiryDate}',
                            ),
                            isThreeLine: true,
                            trailing: v.isRedeemed
                                ? const Chip(label: Text('Used'))
                                : ElevatedButton(
                                    onPressed: () {
                                      ref.read(vouchersProvider.notifier).state =
                                          currentVouchers.map((item) {
                                        if (item.id != v.id) return item;
                                        return item.copyWith(isRedeemed: true);
                                      }).toList();
                                    },
                                    child: const Text('Use'),
                                  ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? HeritageColors.deepMaroon : HeritageColors.warmIvory,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? HeritageColors.gold : const Color(0xFFE0CCA8),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : HeritageColors.deepMaroon,
            ),
          ),
        ),
      ),
    );
  }
}
