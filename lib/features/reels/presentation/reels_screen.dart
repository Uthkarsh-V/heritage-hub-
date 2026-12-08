import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/heritage_theme.dart';
import '../../../data/models/media_models.dart';
import '../../auth/presentation/auth_controller.dart';
import 'reels_controller.dart';
import 'upload_reel_screen.dart';

class ReelsScreen extends ConsumerStatefulWidget {
  const ReelsScreen({super.key});

  @override
  ConsumerState<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends ConsumerState<ReelsScreen> {
  final PageController _pageController = PageController();
  bool _isPaused = false;
  double _progress = 0.25;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!mounted || _isPaused) return;
      setState(() {
        _progress += 0.025;
        if (_progress >= 1.0) _progress = 0.0;
      });
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final lang = ref.watch(languageProvider);
    final reelsState = ref.watch(reelsControllerProvider);
    final auth = ref.watch(authControllerProvider);
    final onboarding = ref.watch(onboardingProvider);

    final activeDistrict = auth.user?.district ?? onboarding.district;
    final interests = auth.user?.interests ?? onboarding.interests;
    final reels = reelsState.visibleReels(
      district: activeDistrict,
      userInterests: interests,
    );

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (reels.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.videocam_off_outlined,
                      size: 54,
                      color: HeritageColors.antiqueGold,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No reels match this filter yet.',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        ref.read(reelsControllerProvider.notifier).clearFilters();
                        ref
                            .read(reelsControllerProvider.notifier)
                            .setFeedType(ReelFeedType.forYou);
                      },
                      child: const Text('Reset to For You'),
                    ),
                  ],
                ),
              ),
            )
          else
            PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              itemCount: reels.length,
              onPageChanged: (_) => setState(() {
                _progress = 0.0;
                _isPaused = false;
              }),
              itemBuilder: (context, index) {
                final reel = reels[index];
                final isFollowed =
                    reelsState.followedCreatorIds.contains(reel.creatorId);
                return _ReelPlayerCard(
                  reel: reel,
                  langCode: lang.code,
                  isFollowed: isFollowed,
                  isPaused: _isPaused,
                  progress: _progress,
                  followLabel: isFollowed ? s.t('following_btn') : s.t('follow'),
                  onTogglePlay: () => setState(() => _isPaused = !_isPaused),
                  onLike: () =>
                      ref.read(reelsControllerProvider.notifier).toggleLike(reel.id),
                  onSave: () =>
                      ref.read(reelsControllerProvider.notifier).toggleSave(reel.id),
                  onShare: () {
                    ref
                        .read(reelsControllerProvider.notifier)
                        .incrementShare(reel.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Shared "${reel.localizedTitle(lang.code)}"'),
                      ),
                    );
                  },
                  onComment: () => _openCommentsSheet(context, reel, s),
                  onFollow: () => ref
                      .read(reelsControllerProvider.notifier)
                      .toggleFollow(reel.creatorId),
                  onHashtagTap: (tag) => ref
                      .read(reelsControllerProvider.notifier)
                      .toggleHashtagFilter(tag),
                  onReport: () => _confirmReport(context, reel, s),
                );
              },
            ),

          // Top overlay controls: Feed Switcher + Challenges + Upload
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      _FeedPill(
                        label: s.t('for_you'),
                        active: reelsState.feedType == ReelFeedType.forYou,
                        onTap: () => ref
                            .read(reelsControllerProvider.notifier)
                            .setFeedType(ReelFeedType.forYou),
                      ),
                      const SizedBox(width: 6),
                      _FeedPill(
                        label: s.t('following'),
                        active: reelsState.feedType == ReelFeedType.following,
                        onTap: () => ref
                            .read(reelsControllerProvider.notifier)
                            .setFeedType(ReelFeedType.following),
                      ),
                      const SizedBox(width: 6),
                      _FeedPill(
                        label: '${s.t('nearby')} ($activeDistrict)',
                        active: reelsState.feedType == ReelFeedType.nearby,
                        onTap: () => ref
                            .read(reelsControllerProvider.notifier)
                            .setFeedType(ReelFeedType.nearby),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: s.t('trending_challenges'),
                        onPressed: () => _openTrendingModal(context, reelsState, s),
                        icon: const Icon(
                          Icons.local_fire_department_rounded,
                          color: HeritageColors.antiqueGold,
                        ),
                      ),
                      IconButton(
                        tooltip: s.t('upload_reel'),
                        onPressed: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<bool>(
                              builder: (_) => const UploadReelScreen(),
                            ),
                          );
                        },
                        icon: const CircleAvatar(
                          radius: 16,
                          backgroundColor: HeritageColors.saffron,
                          child: Icon(Icons.add, color: Colors.white, size: 20),
                        ),
                      ),
                    ],
                  ),
                  if (reelsState.activeHashtag != null ||
                      reelsState.activeSound != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: InputChip(
                          backgroundColor: HeritageColors.deepMaroon,
                          label: Text(
                            reelsState.activeHashtag ?? reelsState.activeSound!,
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                          deleteIconColor: HeritageColors.antiqueGold,
                          onDeleted: () => ref
                              .read(reelsControllerProvider.notifier)
                              .clearFilters(),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openCommentsSheet(
    BuildContext context,
    HeritageReel reel,
    AppStrings s,
  ) async {
    final commentCtrl = TextEditingController();
    final userName =
        ref.read(authControllerProvider).user?.name ?? 'Heritage Explorer';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return Consumer(
          builder: (ctx, ref, _) {
            final latestReel = ref
                .watch(reelsControllerProvider)
                .reels
                .firstWhere((r) => r.id == reel.id, orElse: () => reel);

            return Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                4,
                16,
                MediaQuery.of(ctx).viewInsets.bottom + 18,
              ),
              child: SizedBox(
                height: 360,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${s.t('comments')} (${latestReel.comments.length})',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: latestReel.comments.isEmpty
                          ? const Center(
                              child: Text('Be the first to share a thought!'),
                            )
                          : ListView.separated(
                              itemCount: latestReel.comments.length,
                              separatorBuilder: (_, __) => const Divider(height: 12),
                              itemBuilder: (_, i) {
                                final c = latestReel.comments[i];
                                return ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  leading: CircleAvatar(
                                    radius: 16,
                                    backgroundColor: HeritageColors.warmIvory,
                                    child: Text(
                                      c.authorName[0],
                                      style: const TextStyle(
                                        color: HeritageColors.deepMaroon,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    '${c.authorName} • ${c.timeAgo}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  subtitle: Text(c.text),
                                );
                              },
                            ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: commentCtrl,
                            decoration: InputDecoration(
                              hintText: s.t('add_comment'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            ref
                                .read(reelsControllerProvider.notifier)
                                .addComment(reel.id, userName, commentCtrl.text);
                            commentCtrl.clear();
                          },
                          child: const Icon(Icons.send_rounded),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    commentCtrl.dispose();
  }

  Future<void> _openTrendingModal(
    BuildContext context,
    ReelsState state,
    AppStrings s,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.t('trending_challenges'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Hashtag Challenges',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: state.trendingHashtags.take(8).map((tag) {
                    return ActionChip(
                      avatar: const Icon(Icons.tag, size: 16, color: HeritageColors.saffron),
                      label: Text(tag),
                      onPressed: () {
                        ref
                            .read(reelsControllerProvider.notifier)
                            .toggleHashtagFilter(tag);
                        Navigator.pop(ctx);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Trending Cultural Sounds',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                ...state.trendingSounds.take(5).map(
                      (sound) => ListTile(
                        dense: true,
                        leading: const Icon(
                          Icons.music_note_rounded,
                          color: HeritageColors.deepMaroon,
                        ),
                        title: Text(sound),
                        onTap: () {
                          ref
                              .read(reelsControllerProvider.notifier)
                              .toggleSoundFilter(sound);
                          Navigator.pop(ctx);
                        },
                      ),
                    ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmReport(
    BuildContext context,
    HeritageReel reel,
    AppStrings s,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('report_reel')),
        content: Text(
          'Hide "${reel.localizedTitle('en')}" and send to Heritage Hub moderation?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Report'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      ref.read(reelsControllerProvider.notifier).reportReel(reel.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thank you. Reel reported and hidden.')),
      );
    }
  }
}

class _FeedPill extends StatelessWidget {
  const _FeedPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? HeritageColors.saffron
              : Colors.black.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: active
                ? HeritageColors.antiqueGold
                : Colors.white.withValues(alpha: 0.35),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 11.5,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _ReelPlayerCard extends StatefulWidget {
  const _ReelPlayerCard({
    required this.reel,
    required this.langCode,
    required this.isFollowed,
    required this.isPaused,
    required this.progress,
    required this.followLabel,
    required this.onTogglePlay,
    required this.onLike,
    required this.onSave,
    required this.onShare,
    required this.onComment,
    required this.onFollow,
    required this.onHashtagTap,
    required this.onReport,
  });

  final HeritageReel reel;
  final String langCode;
  final bool isFollowed;
  final bool isPaused;
  final double progress;
  final String followLabel;
  final VoidCallback onTogglePlay;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final VoidCallback onComment;
  final VoidCallback onFollow;
  final ValueChanged<String> onHashtagTap;
  final VoidCallback onReport;

  @override
  State<_ReelPlayerCard> createState() => _ReelPlayerCardState();
}

class _ReelPlayerCardState extends State<_ReelPlayerCard> {
  bool _showHeartBurst = false;

  void _handleDoubleTap() {
    widget.onLike();
    setState(() => _showHeartBurst = true);
    Future<void>.delayed(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => _showHeartBurst = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final reel = widget.reel;
    final gradientColors = _categoryGradient(reel.category);

    return GestureDetector(
      onTap: widget.onTogglePlay,
      onDoubleTap: _handleDoubleTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Cultural vertical stage backdrop (ready for video_player stream when videoUrl is uploaded)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withValues(alpha: 0.25),
                      border: Border.all(
                        color: HeritageColors.antiqueGold.withValues(alpha: 0.6),
                        width: 1.8,
                      ),
                    ),
                    child: Icon(
                      widget.isPaused
                          ? Icons.play_arrow_rounded
                          : _categoryIcon(reel.category),
                      size: 56,
                      color: HeritageColors.antiqueGold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '${reel.durationSeconds}s • ${reel.category} • ${reel.views} views',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Double-tap animated Heart Burst
          Center(
            child: IgnorePointer(
              child: AnimatedScale(
                scale: _showHeartBurst ? 1.25 : 0.0,
                duration: const Duration(milliseconds: 240),
                curve: Curves.elasticOut,
                child: AnimatedOpacity(
                  opacity: _showHeartBurst ? 0.95 : 0.0,
                  duration: const Duration(milliseconds: 220),
                  child: const Icon(
                    Icons.favorite,
                    size: 98,
                    color: HeritageColors.antiqueGold,
                  ),
                ),
              ),
            ),
          ),

          // Bottom readability gradient
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.35),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.85),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Right vertical action bar
          Positioned(
            right: 12,
            bottom: 92,
            child: Column(
              children: [
                _ActionCounter(
                  icon: reel.isLiked ? Icons.favorite : Icons.favorite_border,
                  color: reel.isLiked ? Colors.redAccent : Colors.white,
                  count: '${reel.likes}',
                  onTap: widget.onLike,
                ),
                const SizedBox(height: 16),
                _ActionCounter(
                  icon: Icons.chat_bubble_outline_rounded,
                  color: Colors.white,
                  count: '${reel.comments.length}',
                  onTap: widget.onComment,
                ),
                const SizedBox(height: 16),
                _ActionCounter(
                  icon: Icons.share_outlined,
                  color: Colors.white,
                  count: '${reel.shares}',
                  onTap: widget.onShare,
                ),
                const SizedBox(height: 16),
                _ActionCounter(
                  icon: reel.isSaved ? Icons.bookmark : Icons.bookmark_border,
                  color: reel.isSaved ? HeritageColors.antiqueGold : Colors.white,
                  count: '${reel.saves}',
                  onTap: widget.onSave,
                ),
                const SizedBox(height: 12),
                IconButton(
                  onPressed: widget.onReport,
                  icon: const Icon(Icons.flag_outlined, color: Colors.white70),
                ),
              ],
            ),
          ),

          // Bottom creator, location, title, hashtags, sound, and progress bar
          Positioned(
            left: 14,
            right: 78,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: HeritageColors.antiqueGold,
                      child: Text(
                        reel.creatorName[0],
                        style: const TextStyle(
                          color: HeritageColors.royalMaroon,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        reel.creatorName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                          color: widget.isFollowed
                              ? HeritageColors.antiqueGold
                              : Colors.white70,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: widget.onFollow,
                      child: Text(
                        widget.followLabel,
                        style: const TextStyle(fontSize: 11.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  reel.localizedTitle(widget.langCode),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 14,
                      color: HeritageColors.antiqueGold,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${reel.location} • ${reel.district}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: reel.hashtags.map((h) {
                    return InkWell(
                      onTap: () => widget.onHashtagTap(h),
                      child: Text(
                        h,
                        style: const TextStyle(
                          color: HeritageColors.antiqueGold,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.music_note, size: 14, color: Colors.white70),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        reel.soundName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: widget.progress,
                  minHeight: 2.5,
                  backgroundColor: Colors.white24,
                  color: HeritageColors.antiqueGold,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _categoryGradient(String category) {
    switch (category) {
      case 'Dance':
        return [const Color(0xFF8E2438), const Color(0xFFD9641E)];
      case 'Festival':
        return [const Color(0xFF6D1B2D), const Color(0xFFB54B1B)];
      case 'Temple':
        return [const Color(0xFF532318), const Color(0xFFB37B1F)];
      case 'Food':
        return [const Color(0xFF7B2E19), const Color(0xFFE67822)];
      default:
        return [HeritageColors.royalMaroon, const Color(0xFF633B1A)];
    }
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Dance':
        return Icons.celebration_rounded;
      case 'Music':
        return Icons.music_note_rounded;
      case 'Food':
        return Icons.restaurant_rounded;
      case 'Temple':
        return Icons.temple_hindu_rounded;
      case 'Art':
        return Icons.palette_rounded;
      case 'Festival':
        return Icons.festival_rounded;
      default:
        return Icons.auto_stories_rounded;
    }
  }
}

class _ActionCounter extends StatelessWidget {
  const _ActionCounter({
    required this.icon,
    required this.color,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 3),
          Text(
            count,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
