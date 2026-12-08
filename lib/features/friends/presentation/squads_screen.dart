import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/heritage_theme.dart';
import '../../../data/models/cultural_models.dart';
import '../../../data/models/user_model.dart';
import '../../auth/presentation/auth_controller.dart';

final squadsProvider = StateProvider<List<SquadModel>>((ref) {
  return ref.read(heritageRepositoryProvider).getSquads();
});

final friendIdsProvider = StateProvider<Set<String>>((ref) {
  return {'u2', 'u3', 'u5'};
});

final pendingRequestsProvider = StateProvider<Set<String>>((ref) {
  return {'u4', 'u6'};
});

class SquadsScreen extends ConsumerStatefulWidget {
  const SquadsScreen({super.key});

  @override
  ConsumerState<SquadsScreen> createState() => _SquadsScreenState();
}

class _SquadsScreenState extends ConsumerState<SquadsScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final squads = ref.watch(squadsProvider);
    final users = ref.watch(heritageRepositoryProvider).getLeaderboardUsers();
    final friends = ref.watch(friendIdsProvider);
    final pending = ref.watch(pendingRequestsProvider);

    final filteredUsers = users.where((u) {
      if (_search.trim().isEmpty) return true;
      return u.name.toLowerCase().contains(_search.toLowerCase()) ||
          u.district.toLowerCase().contains(_search.toLowerCase());
    }).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Friends & Squads'),
          actions: [
            IconButton(
              tooltip: 'Create Squad',
              onPressed: () => _openCreateSquadDialog(context, squads),
              icon: const Icon(Icons.group_add_outlined, color: HeritageColors.deepMaroon),
            ),
          ],
          bottom: const TabBar(
            labelColor: HeritageColors.deepMaroon,
            indicatorColor: HeritageColors.saffron,
            tabs: [
              Tab(text: 'Squads & Challenges'),
              Tab(text: 'Friends & Creators'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Squads & Squad Leaderboard
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...squads.map((sq) {
                  final progress = (sq.challengeProgress / sq.challengeTarget).clamp(0.0, 1.0);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SquadDetailScreen(squadId: sq.id),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const CircleAvatar(
                                  backgroundColor: HeritageColors.deepMaroon,
                                  child: Icon(Icons.groups, color: HeritageColors.antiqueGold),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(sq.name, style: Theme.of(context).textTheme.titleMedium),
                                      Text('${sq.district} • ${sq.memberIds.length} members'),
                                    ],
                                  ),
                                ),
                                Chip(label: Text('${sq.points} pts')),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text('Challenge: ${sq.challengeTitle}',
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                            const SizedBox(height: 6),
                            LinearProgressIndicator(
                              value: progress,
                              minHeight: 7,
                              borderRadius: BorderRadius.circular(8),
                              color: HeritageColors.saffron,
                              backgroundColor: HeritageColors.warmIvory,
                            ),
                            const SizedBox(height: 4),
                            Text('${sq.challengeProgress} / ${sq.challengeTarget} completed',
                                style: const TextStyle(fontSize: 11.5, color: HeritageColors.mutedUmber)),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),

            // Tab 2: Friends Search & Requests
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: const InputDecoration(
                    hintText: 'Search friends or creators by name/district...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 12),
                if (pending.isNotEmpty) ...[
                  Text('Friend Requests', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  ...pending.map((uid) {
                    final u = users.firstWhere((e) => e.id == uid, orElse: () => users.first);
                    return Card(
                      child: ListTile(
                        title: Text(u.name),
                        subtitle: Text('${u.district} • ${u.handle}'),
                        trailing: ElevatedButton(
                          onPressed: () {
                            ref.read(pendingRequestsProvider.notifier).state =
                                {...pending}..remove(uid);
                            ref.read(friendIdsProvider.notifier).state =
                                {...friends, uid};
                          },
                          child: const Text('Accept'),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                ],
                Text('Discover Explorers', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                ...filteredUsers.map((AppUser u) {
                  final isFriend = friends.contains(u.id);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: HeritageColors.warmIvory,
                        child: Text(u.name[0],
                            style: const TextStyle(
                              color: HeritageColors.deepMaroon,
                              fontWeight: FontWeight.w700,
                            )),
                      ),
                      title: Text(u.name),
                      subtitle: Text('${u.district} • ${u.points} pts'),
                      trailing: OutlinedButton(
                        onPressed: () {
                          final next = {...friends};
                          if (isFriend) {
                            next.remove(u.id);
                          } else {
                            next.add(u.id);
                          }
                          ref.read(friendIdsProvider.notifier).state = next;
                        },
                        child: Text(isFriend ? 'Friends ✓' : 'Add Friend'),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openCreateSquadDialog(
    BuildContext context,
    List<SquadModel> squads,
  ) async {
    final nameCtrl = TextEditingController();
    final challengeCtrl =
        TextEditingController(text: 'Visit 3 jathras together this month');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Cultural Squad'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Squad Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: challengeCtrl,
              decoration: const InputDecoration(labelText: 'Monthly Challenge'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              final newSquad = SquadModel(
                id: 'sq_${DateTime.now().millisecondsSinceEpoch}',
                name: nameCtrl.text.trim(),
                district: ref.read(authControllerProvider).user?.district ?? 'Mysuru',
                memberIds: const ['u1', 'u3'],
                challengeTitle: challengeCtrl.text.trim(),
                challengeProgress: 0,
                challengeTarget: 3,
                points: 100,
              );
              ref.read(squadsProvider.notifier).state = [newSquad, ...squads];
              Navigator.pop(ctx);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    challengeCtrl.dispose();
  }
}

class SquadDetailScreen extends ConsumerStatefulWidget {
  const SquadDetailScreen({super.key, required this.squadId});
  final String squadId;

  @override
  ConsumerState<SquadDetailScreen> createState() => _SquadDetailScreenState();
}

class _SquadDetailScreenState extends ConsumerState<SquadDetailScreen> {
  final _msgCtrl = TextEditingController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final squads = ref.watch(squadsProvider);
    final squad = squads.firstWhere((s) => s.id == widget.squadId);
    final userName = ref.watch(authControllerProvider).user?.name ?? 'Kavya Gowda';

    return Scaffold(
      appBar: AppBar(
        title: Text(squad.name),
        actions: [
          IconButton(
            tooltip: 'Invite via WhatsApp / Link',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Invite link copied: https://heritagehub.in/squad/${squad.id}',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(squad.challengeTitle,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(
                      'Progress: ${squad.challengeProgress}/${squad.challengeTarget} • Squad Points: ${squad.points}',
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: HeritageColors.saffron),
                      onPressed: () {
                        ref.read(squadsProvider.notifier).state = squads.map((sq) {
                          if (sq.id != squad.id) return sq;
                          final nextProg =
                              (sq.challengeProgress + 1).clamp(0, sq.challengeTarget);
                          return sq.copyWith(
                            challengeProgress: nextProg,
                            points: sq.points + 80,
                          );
                        }).toList();
                        ref.read(authControllerProvider.notifier).awardPoints(80);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Squad Group Check-In complete! +80 pts earned.'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text('Squad Group Check-In (+80 pts)'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: squad.messages.length,
              itemBuilder: (_, i) {
                final m = squad.messages[i];
                return Card(
                  child: ListTile(
                    title: Text('${m.senderName} • ${m.timeAgo}',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                    subtitle: Text(m.text),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      decoration: const InputDecoration(hintText: 'Message your squad...'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      final text = _msgCtrl.text.trim();
                      if (text.isEmpty) return;
                      ref.read(squadsProvider.notifier).state = squads.map((sq) {
                        if (sq.id != squad.id) return sq;
                        return sq.copyWith(
                          messages: [
                            ...sq.messages,
                            SquadMessage(
                              id: 'sm_${DateTime.now().millisecondsSinceEpoch}',
                              senderName: userName,
                              text: text,
                              timeAgo: 'Just now',
                            ),
                          ],
                        );
                      }).toList();
                      _msgCtrl.clear();
                    },
                    child: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
