import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/india_regions.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/heritage_theme.dart';
import '../../../core/widgets/heritage_patterns.dart';
import '../../../data/models/cultural_models.dart';
import '../../../data/models/media_models.dart';
import '../../auth/presentation/auth_controller.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, required this.onSwitchTab});

  final ValueChanged<int> onSwitchTab;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final lang = ref.watch(languageProvider);
    final auth = ref.watch(authControllerProvider);
    final onboarding = ref.watch(onboardingProvider);
    final repo = ref.watch(heritageRepositoryProvider);

    final user = auth.user;
    final activeDistrict = user?.district ?? onboarding.district;
    final activeState = user?.state ?? onboarding.state;

    final allReels = repo.getReels();
    final allPhotos = repo.getPhotos();
    final allEvents = repo.getEvents();
    final allShops = repo.getShops();
    final notifications = repo.getNotifications();
    final unreadCount = notifications.where((n) => !n.isRead).length;

    final query = _searchQuery.trim().toLowerCase();
    final filteredEvents = allEvents.where((e) {
      if (query.isEmpty) return true;
      return e.title.toLowerCase().contains(query) ||
          e.district.toLowerCase().contains(query) ||
          e.eventType.toLowerCase().contains(query);
    }).toList()
      ..sort((a, b) {
        final aLocal = a.district == activeDistrict ? 0 : 1;
        final bLocal = b.district == activeDistrict ? 0 : 1;
        return aLocal.compareTo(bLocal);
      });

    final filteredReels = allReels.where((r) {
      if (query.isEmpty) return true;
      return r.title.toLowerCase().contains(query) ||
          r.district.toLowerCase().contains(query) ||
          r.category.toLowerCase().contains(query);
    }).toList();

    final photoOfDay = allPhotos.firstWhere(
      (p) => p.isPhotoOfDay,
      orElse: () => allPhotos.first,
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const Icon(Icons.temple_hindu_rounded, color: HeritageColors.deepMaroon),
            const SizedBox(width: 8),
            Text(s.t('app_name')),
          ],
        ),
        actions: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _openDistrictPicker(context, activeState, activeDistrict),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: HeritageColors.warmIvory,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: HeritageColors.gold.withValues(alpha: 0.5),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.location_on, size: 15, color: HeritageColors.saffron),
                  const SizedBox(width: 4),
                  Text(
                    activeDistrict,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: HeritageColors.deepMaroon,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Stack(
            children: [
              IconButton(
                onPressed: () => context.push('/notifications'),
                icon: const Icon(Icons.notifications_outlined),
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 10,
                  top: 10,
                  child: CircleAvatar(
                    radius: 7,
                    backgroundColor: HeritageColors.saffron,
                    child: Text(
                      '$unreadCount',
                      style: const TextStyle(fontSize: 9, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            tooltip: 'Profile & Passport',
            onPressed: () => context.push('/profile'),
            icon: const Icon(Icons.account_circle_outlined),
          ),
          IconButton(
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: HeritagePatternBackdrop(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            // Search Bar
            TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: s.t('search_heritage'),
                prefixIcon: const Icon(Icons.search, color: HeritageColors.deepMaroon),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _searchQuery = ''),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 14),

            // Cultural Stories Strip (Instagram-style glowing saffron/gold rings)
            _CulturalStoriesStrip(
              onOpenStory: (title, subtitle, tabIndex) =>
                  _openStoryViewer(context, title, subtitle, tabIndex),
            ),
            const SizedBox(height: 14),

            // Welcome & Passport Hero Card
            HeritageFadeSlide(
              child: _WelcomeHeroCard(
                greeting: s.t('good_namaskara'),
                userName: user?.name ?? 'Kavya Gowda',
                district: activeDistrict,
                points: user?.points ?? 1420,
                stamps: user?.passportStamps ?? 11,
                badges: user?.badges ?? const ['Gold Reel Creator'],
              ),
            ),
            const SizedBox(height: 16),

            // Quick Action Chips
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _QuickPill(
                    icon: Icons.emoji_events_rounded,
                    label: s.t('leaderboard_shortcut'),
                    onTap: () => widget.onSwitchTab(4),
                  ),
                  _QuickPill(
                    icon: Icons.groups_rounded,
                    label: s.t('squads_shortcut'),
                    onTap: () => context.push('/squads'),
                  ),
                  _QuickPill(
                    icon: Icons.verified_outlined,
                    label: s.t('passport_shortcut'),
                    onTap: () => context.push('/unique'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Live Jathra Banner
            _LiveJathraBanner(
              event: allEvents.firstWhere((e) => e.isLiveNow, orElse: () => allEvents.first),
              langCode: lang.code,
              onTap: () => widget.onSwitchTab(3),
            ),
            const SizedBox(height: 22),

            // Trending Reels Section
            _SectionHeader(
              title: s.t('featured_reels'),
              actionLabel: s.t('see_all'),
              onAction: () => widget.onSwitchTab(1),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 210,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: filteredReels.take(6).length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final reel = filteredReels[index];
                  return _ReelPreviewCard(
                    reel: reel,
                    langCode: lang.code,
                    onTap: () => widget.onSwitchTab(1),
                  );
                },
              ),
            ),
            const SizedBox(height: 22),

            // Photo of the Day Spotlight
            _SectionHeader(
              title: s.t('photo_of_day'),
              actionLabel: s.t('see_all'),
              onAction: () => widget.onSwitchTab(2),
            ),
            const SizedBox(height: 10),
            _PhotoSpotlightCard(
              photo: photoOfDay,
              langCode: lang.code,
              onTap: () => widget.onSwitchTab(2),
            ),
            const SizedBox(height: 22),

            // Upcoming Regional Events
            _SectionHeader(
              title: s.t('upcoming_events'),
              actionLabel: s.t('see_all'),
              onAction: () => widget.onSwitchTab(3),
            ),
            const SizedBox(height: 10),
            ...filteredEvents.take(4).map(
                  (event) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _EventSummaryCard(
                      event: event,
                      langCode: lang.code,
                      goingLabel: s.t('going'),
                      freeLabel: s.t('free_entry'),
                      onTap: () => widget.onSwitchTab(3),
                    ),
                  ),
                ),
            const SizedBox(height: 14),

            // Nearby Artisan Bazaar Preview
            _SectionHeader(
              title: s.t('nearby_bazaar'),
              actionLabel: s.t('see_all'),
              onAction: () => widget.onSwitchTab(5),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 148,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: allShops.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) => _ShopMiniCard(
                  shop: allShops[i],
                  onTap: () => widget.onSwitchTab(5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openDistrictPicker(
    BuildContext context,
    String currentState,
    String currentDistrict,
  ) async {
    String selectedState = currentState;
    String selectedDistrict = currentDistrict;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final districts =
                IndiaRegions.stateDistricts[selectedState] ?? const ['Mysuru'];
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Select Region',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedState,
                    items: IndiaRegions.stateDistricts.keys
                        .map((st) => DropdownMenuItem(value: st, child: Text(st)))
                        .toList(),
                    onChanged: (val) {
                      if (val == null) return;
                      setModalState(() {
                        selectedState = val;
                        selectedDistrict = IndiaRegions.stateDistricts[val]!.first;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: districts.map((d) {
                      final active = d == selectedDistrict;
                      return ChoiceChip(
                        label: Text(
                          d,
                          style: TextStyle(
                            color: active ? Colors.white : HeritageColors.charcoal,
                          ),
                        ),
                        selected: active,
                        selectedColor: HeritageColors.deepMaroon,
                        onSelected: (_) => setModalState(() => selectedDistrict = d),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      ref
                          .read(authControllerProvider.notifier)
                          .updateRegion(selectedState, selectedDistrict);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Apply Region'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openStoryViewer(
    BuildContext context,
    String title,
    String subtitle,
    int targetTab,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: HeritageColors.royalMaroon,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(
                  value: 0.72,
                  color: HeritageColors.antiqueGold,
                  backgroundColor: Colors.white24,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: HeritageColors.saffron,
                      child: Icon(Icons.temple_hindu_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: HeritageColors.antiqueGold,
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
                const Spacer(),
                const Icon(
                  Icons.auto_awesome,
                  size: 64,
                  color: HeritageColors.antiqueGold,
                ),
                const SizedBox(height: 18),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HeritageColors.saffron,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    widget.onSwitchTab(targetTab);
                  },
                  child: const Text('Explore Now →'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CulturalStoriesStrip extends StatelessWidget {
  const _CulturalStoriesStrip({required this.onOpenStory});

  final void Function(String title, String subtitle, int targetTab) onOpenStory;

  @override
  Widget build(BuildContext context) {
    const stories = [
      ('Live Karaga', 'Midnight floral procession live tonight in Bengaluru Pete!', Icons.local_fire_department, 3),
      ('Dasara Reels', 'Top 12 Dollu Kunitha & folk reels from Mysuru', Icons.play_circle_fill, 1),
      ('Photo Contest', 'Weekly Theme: Temple Architecture & Street Food', Icons.camera_alt, 2),
      ('Silk Trail', 'Explore Mysuru Silk & Sandalwood Bazaar with map', Icons.storefront, 5),
      ('Hampi AR', 'View 1545 CE Vijayanagara Bazaar in AR Time Travel', Icons.history_edu, 4),
    ];

    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: stories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final st = stories[i];
          return InkWell(
            onTap: () => onOpenStory(st.$1, st.$2, st.$4),
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 68,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2.8),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [HeritageColors.saffron, HeritageColors.gold, HeritageColors.deepMaroon],
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 27,
                      backgroundColor: HeritageColors.cream,
                      child: CircleAvatar(
                        radius: 24.5,
                        backgroundColor: HeritageColors.warmIvory,
                        child: Icon(st.$3, color: HeritageColors.deepMaroon, size: 22),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    st.$1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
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

class _WelcomeHeroCard extends StatelessWidget {
  const _WelcomeHeroCard({
    required this.greeting,
    required this.userName,
    required this.district,
    required this.points,
    required this.stamps,
    required this.badges,
  });

  final String greeting;
  final String userName;
  final String district;
  final int points;
  final int stamps;
  final List<String> badges;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [HeritageColors.royalMaroon, HeritageColors.deepMaroon],
        ),
        boxShadow: [
          BoxShadow(
            color: HeritageColors.deepMaroon.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$greeting, $userName!',
                      style: const TextStyle(
                        color: HeritageColors.antiqueGold,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Exploring $district heritage & festivals',
                      style: const TextStyle(
                        color: HeritageColors.cream,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: HeritageColors.antiqueGold.withValues(alpha: 0.55),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      '$points',
                      style: const TextStyle(
                        color: HeritageColors.antiqueGold,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                    const Text(
                      'PTS',
                      style: TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _StatBadge(icon: Icons.book_outlined, text: '$stamps Stamps'),
              const SizedBox(width: 10),
              if (badges.isNotEmpty)
                _StatBadge(icon: Icons.workspace_premium, text: badges.first),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: HeritageColors.antiqueGold),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: HeritageColors.cream,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickPill extends StatelessWidget {
  const _QuickPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        avatar: Icon(icon, size: 17, color: HeritageColors.deepMaroon),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        onPressed: onTap,
      ),
    );
  }
}

class _LiveJathraBanner extends StatelessWidget {
  const _LiveJathraBanner({
    required this.event,
    required this.langCode,
    required this.onTap,
  });

  final HeritageEvent event;
  final String langCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [HeritageColors.saffron, Color(0xFFD6511A)],
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.campaign_rounded, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: HeritageColors.royalMaroon,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'LIVE JATHRA • +50 PTS CHECK-IN',
                      style: TextStyle(
                        color: HeritageColors.antiqueGold,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    event.localizedTitle(langCode),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${event.venue} • ${event.dateLabel}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
          ),
        ),
        TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }
}

class _ReelPreviewCard extends StatelessWidget {
  const _ReelPreviewCard({
    required this.reel,
    required this.langCode,
    required this.onTap,
  });

  final HeritageReel reel;
  final String langCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: 148,
        child: Stack(
          children: [
            Positioned.fill(
              child: HeritageArtworkImage(
                imageUrl: reel.thumbnailUrl,
                fallbackIcon: Icons.play_circle_outline_rounded,
                accentColor: HeritageColors.saffron,
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.78),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  reel.category,
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reel.localizedTitle(langCode),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.favorite, size: 12, color: HeritageColors.antiqueGold),
                      const SizedBox(width: 4),
                      Text(
                        '${reel.likes}',
                        style: const TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoSpotlightCard extends StatelessWidget {
  const _PhotoSpotlightCard({
    required this.photo,
    required this.langCode,
    required this.onTap,
  });

  final HeritagePhoto photo;
  final String langCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 155,
              width: double.infinity,
              child: HeritageArtworkImage(
                imageUrl: photo.imageUrl,
                fallbackIcon: Icons.photo_camera_back_rounded,
                accentColor: HeritageColors.gold,
                title: photo.title,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: HeritageColors.warmIvory,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          photo.contestTheme ?? photo.category,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: HeritageColors.deepMaroon,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${photo.likes} likes',
                        style: const TextStyle(
                          fontSize: 12,
                          color: HeritageColors.mutedUmber,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    photo.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    photo.localizedStory(langCode),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventSummaryCard extends StatelessWidget {
  const _EventSummaryCard({
    required this.event,
    required this.langCode,
    required this.goingLabel,
    required this.freeLabel,
    required this.onTap,
  });

  final HeritageEvent event;
  final String langCode;
  final String goingLabel;
  final String freeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              SizedBox(
                width: 74,
                height: 74,
                child: HeritageArtworkImage(
                  imageUrl: event.imageUrl,
                  fallbackIcon: Icons.festival_rounded,
                  accentColor: HeritageColors.deepMaroon,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: HeritageColors.warmIvory,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            event.eventType,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: HeritageColors.deepMaroon,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (event.isVerifiedOrganiser)
                          const Icon(
                            Icons.verified,
                            size: 14,
                            color: HeritageColors.templeGreen,
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      event.localizedTitle(langCode),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${event.district} • ${event.dateLabel}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Text(
                          event.isFree ? freeLabel : '₹${event.entryFeeInr}',
                          style: const TextStyle(
                            color: HeritageColors.templeGreen,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${event.goingCount} $goingLabel',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: HeritageColors.mutedUmber,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShopMiniCard extends StatelessWidget {
  const _ShopMiniCard({required this.shop, required this.onTap});

  final ArtisanShop shop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: HeritageColors.warmIvory,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        shop.category,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: HeritageColors.deepMaroon,
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.star, size: 14, color: HeritageColors.gold),
                    const SizedBox(width: 2),
                    Text(
                      '${shop.rating}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  shop.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14),
                ),
                const Spacer(),
                Row(
                  children: [
                    Text(
                      '${shop.distanceKm} km',
                      style: const TextStyle(fontSize: 11.5, color: HeritageColors.mutedUmber),
                    ),
                    const Spacer(),
                    if (shop.acceptsVoucher)
                      const Text(
                        'Voucher OK',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: HeritageColors.templeGreen,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
