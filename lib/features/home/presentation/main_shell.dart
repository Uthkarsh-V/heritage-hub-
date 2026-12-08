import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/heritage_theme.dart';
import '../../events/presentation/events_screen.dart';
import '../../leaderboard/presentation/leaderboard_screen.dart';
import '../../photos/presentation/photos_screen.dart';
import '../../reels/presentation/reels_screen.dart';
import '../../shopping/presentation/bazaar_screen.dart';
import 'home_screen.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);

    final pages = [
      HomeScreen(onSwitchTab: (i) => setState(() => _index = i)),
      const ReelsScreen(),
      const PhotosScreen(),
      const EventsScreen(),
      const LeaderboardScreen(),
      const BazaarScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: HeritageColors.deepMaroon,
        foregroundColor: HeritageColors.antiqueGold,
        onPressed: () => context.push('/bot'),
        icon: const Icon(Icons.auto_awesome),
        label: Text(
          s.t('hub_mitra'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (val) => setState(() => _index = val),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded, color: HeritageColors.deepMaroon),
            label: s.t('tab_home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.video_collection_outlined),
            selectedIcon: const Icon(Icons.video_collection_rounded, color: HeritageColors.deepMaroon),
            label: s.t('tab_reels'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.photo_outlined),
            selectedIcon: const Icon(Icons.photo_rounded, color: HeritageColors.deepMaroon),
            label: s.t('tab_photos'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.event_outlined),
            selectedIcon: const Icon(Icons.event_rounded, color: HeritageColors.deepMaroon),
            label: s.t('tab_events'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.emoji_events_outlined),
            selectedIcon: const Icon(Icons.emoji_events_rounded, color: HeritageColors.deepMaroon),
            label: s.t('tab_leaderboard'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.store_outlined),
            selectedIcon: const Icon(Icons.store_rounded, color: HeritageColors.deepMaroon),
            label: s.t('tab_bazaar'),
          ),
        ],
      ),
    );
  }
}
