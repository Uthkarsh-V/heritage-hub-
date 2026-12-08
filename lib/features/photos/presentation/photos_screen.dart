import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/india_regions.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/heritage_theme.dart';
import '../../../core/widgets/heritage_patterns.dart';
import '../../../data/models/media_models.dart';
import '../../auth/presentation/auth_controller.dart';
import 'photos_controller.dart';

class PhotosScreen extends ConsumerStatefulWidget {
  const PhotosScreen({super.key});

  @override
  ConsumerState<PhotosScreen> createState() => _PhotosScreenState();
}

class _PhotosScreenState extends ConsumerState<PhotosScreen> {
  int _modeIndex = 0; // 0 = Feed, 1 = Contests, 2 = Grid Profile

  static const _contestThemes = [
    'Temple Architecture',
    'Street Food',
    'Folk Costumes',
  ];

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final lang = ref.watch(languageProvider);
    final photosState = ref.watch(photosControllerProvider);
    final photos = photosState.visiblePhotos;
    final photoOfDay = photosState.photos.firstWhere(
      (p) => p.isPhotoOfDay,
      orElse: () => photosState.photos.first,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('tab_photos')),
        actions: [
          IconButton(
            tooltip: 'Upload Photo',
            onPressed: () => _openUploadDialog(context),
            icon: const Icon(Icons.add_a_photo_outlined, color: HeritageColors.deepMaroon),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, icon: Icon(Icons.view_agenda_outlined), label: Text('Feed')),
                ButtonSegment(value: 1, icon: Icon(Icons.emoji_events_outlined), label: Text('Contests')),
                ButtonSegment(value: 2, icon: Icon(Icons.grid_on), label: Text('Grid')),
              ],
              selected: {_modeIndex},
              onSelectionChanged: (val) => setState(() => _modeIndex = val.first),
            ),
          ),
          if (_modeIndex == 1)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All Themes'),
                      selected: photosState.activeContestTheme == null,
                      onSelected: (_) =>
                          ref.read(photosControllerProvider.notifier).setContestTheme(null),
                    ),
                  ),
                  ..._contestThemes.map((t) {
                    final selected = photosState.activeContestTheme == t;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(t),
                        selected: selected,
                        onSelected: (_) =>
                            ref.read(photosControllerProvider.notifier).setContestTheme(t),
                      ),
                    );
                  }),
                ],
              ),
            ),
          Expanded(
            child: _modeIndex == 2
                ? _buildGridProfile(photosState.photos)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
                    itemCount: photos.length + (_modeIndex == 0 ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (_modeIndex == 0 && index == 0) {
                        return _PhotoOfDayBanner(
                          photo: photoOfDay,
                          langCode: lang.code,
                        );
                      }
                      final photo = photos[_modeIndex == 0 ? index - 1 : index];
                      return _PhotoFeedCard(
                        photo: photo,
                        langCode: lang.code,
                        onLike: () => ref
                            .read(photosControllerProvider.notifier)
                            .toggleLike(photo.id),
                        onComment: () => _openComments(context, photo),
                        onSave: () => _openCollectionPicker(context, photo, photosState.collections),
                        onDownload: () => _openWatermarkDownload(context, photo),
                        onReport: () {
                          ref.read(photosControllerProvider.notifier).reportPhoto(photo.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Photo reported and hidden.')),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridProfile(List<HeritagePhoto> allPhotos) {
    final sorted = [...allPhotos]..sort((a, b) => b.likes.compareTo(a.likes));
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 92),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
      ),
      itemCount: sorted.length,
      itemBuilder: (context, i) {
        final p = sorted[i];
        return InkWell(
          onTap: () => _openWatermarkDownload(context, p),
          child: Stack(
            fit: StackFit.expand,
            children: [
              HeritageArtworkImage(
                imageUrl: p.imageUrl,
                fallbackIcon: Icons.photo_camera_back_rounded,
                accentColor: i < 3 ? HeritageColors.saffron : HeritageColors.deepMaroon,
                title: p.title,
                borderRadius: BorderRadius.circular(10),
              ),
              if (i < 3 || p.isPhotoOfDay)
                const Positioned(
                  top: 6,
                  right: 6,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: HeritageColors.antiqueGold,
                    child: Icon(Icons.star, size: 12, color: HeritageColors.royalMaroon),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openComments(BuildContext context, HeritagePhoto photo) async {
    final ctrl = TextEditingController();
    final userName = ref.read(authControllerProvider).user?.name ?? 'Explorer';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final latest = ref
              .watch(photosControllerProvider)
              .photos
              .firstWhere((p) => p.id == photo.id, orElse: () => photo);
          return Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              4,
              16,
              MediaQuery.of(ctx).viewInsets.bottom + 18,
            ),
            child: SizedBox(
              height: 320,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Comments (${latest.comments.length})',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Expanded(
                    child: latest.comments.isEmpty
                        ? const Center(child: Text('Share appreciation for this capture!'))
                        : ListView.builder(
                            itemCount: latest.comments.length,
                            itemBuilder: (_, i) {
                              final c = latest.comments[i];
                              return ListTile(
                                dense: true,
                                title: Text('${c.authorName} • ${c.timeAgo}',
                                    style: const TextStyle(fontWeight: FontWeight.w700)),
                                subtitle: Text(c.text),
                              );
                            },
                          ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ctrl,
                          decoration: const InputDecoration(hintText: 'Add a comment...'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          ref
                              .read(photosControllerProvider.notifier)
                              .addComment(photo.id, userName, ctrl.text);
                          ctrl.clear();
                        },
                        child: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    ctrl.dispose();
  }

  Future<void> _openCollectionPicker(
    BuildContext context,
    HeritagePhoto photo,
    List<String> collections,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Save to Collection', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            ...collections.map(
              (col) => ListTile(
                leading: const Icon(Icons.collections_bookmark, color: HeritageColors.deepMaroon),
                title: Text(col),
                onTap: () {
                  ref.read(photosControllerProvider.notifier).saveToCollection(photo.id, col);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Saved to "$col" collection')),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openWatermarkDownload(BuildContext context, HeritagePhoto photo) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Download with Creator Credit'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 170,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  HeritageArtworkImage(
                    imageUrl: photo.imageUrl,
                    fallbackIcon: Icons.photo_camera,
                    accentColor: HeritageColors.deepMaroon,
                    title: photo.title,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '© ${photo.creatorName} • Heritage Hub',
                        style: const TextStyle(
                          color: HeritageColors.antiqueGold,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Watermarked image protects ${photo.creatorName}\'s credit when shared on WhatsApp or Instagram.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Saved "${photo.title}" with watermark & creator credit.'),
                ),
              );
            },
            icon: const Icon(Icons.download_rounded),
            label: const Text('Save Photo'),
          ),
        ],
      ),
    );
  }

  Future<void> _openUploadDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final storyCtrl = TextEditingController();
    final locationCtrl = TextEditingController();
    String district = ref.read(authControllerProvider).user?.district ?? 'Mysuru';
    String category = 'Temple';
    String contestTheme = _contestThemes.first;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            4,
            18,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Upload Heritage Photo (+10 pts)',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Photo Title'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: locationCtrl,
                  decoration: const InputDecoration(labelText: 'Location / Spot'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: storyCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Story / Caption behind photo'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: district,
                  decoration: const InputDecoration(labelText: 'District'),
                  items: IndiaRegions.stateDistricts['Karnataka']!
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => district = v);
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: contestTheme,
                  decoration: const InputDecoration(labelText: 'Weekly Contest Entry'),
                  items: _contestThemes
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => contestTheme = v);
                  },
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    ref.read(photosControllerProvider.notifier).uploadPhoto(
                          title: titleCtrl.text,
                          story: storyCtrl.text.isEmpty
                              ? 'Captured live in $district.'
                              : storyCtrl.text,
                          location: locationCtrl.text.isEmpty
                              ? district
                              : locationCtrl.text,
                          district: district,
                          category: category,
                          contestTheme: contestTheme,
                        );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Photo uploaded to Weekly Contest! +10 pts earned.'),
                      ),
                    );
                  },
                  child: const Text('Publish Photo (+10 pts)'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    titleCtrl.dispose();
    storyCtrl.dispose();
    locationCtrl.dispose();
  }
}

class _PhotoOfDayBanner extends StatelessWidget {
  const _PhotoOfDayBanner({required this.photo, required this.langCode});

  final HeritagePhoto photo;
  final String langCode;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [HeritageColors.royalMaroon, HeritageColors.saffron],
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, color: HeritageColors.antiqueGold, size: 34),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PHOTO OF THE DAY',
                  style: TextStyle(
                    color: HeritageColors.antiqueGold,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  photo.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                Text(
                  'By ${photo.creatorName} • ${photo.district}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoFeedCard extends StatelessWidget {
  const _PhotoFeedCard({
    required this.photo,
    required this.langCode,
    required this.onLike,
    required this.onComment,
    required this.onSave,
    required this.onDownload,
    required this.onReport,
  });

  final HeritagePhoto photo;
  final String langCode;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onSave;
  final VoidCallback onDownload;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: HeritageColors.warmIvory,
              child: Text(
                photo.creatorName[0],
                style: const TextStyle(
                  color: HeritageColors.deepMaroon,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            title: Text(photo.creatorName, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${photo.location} • ${photo.contestTheme ?? photo.category}'),
            trailing: IconButton(
              icon: const Icon(Icons.flag_outlined, size: 20),
              onPressed: onReport,
            ),
          ),
          SizedBox(
            height: 195,
            width: double.infinity,
            child: HeritageArtworkImage(
              imageUrl: photo.imageUrl,
              fallbackIcon: Icons.photo_camera_rounded,
              accentColor: HeritageColors.gold,
              title: photo.title,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(photo.title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  photo.localizedStory(langCode),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    IconButton(
                      onPressed: onLike,
                      icon: Icon(
                        photo.isLiked ? Icons.favorite : Icons.favorite_border,
                        color: photo.isLiked ? Colors.redAccent : HeritageColors.deepMaroon,
                      ),
                    ),
                    Text('${photo.likes}'),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: onComment,
                      icon: const Icon(Icons.chat_bubble_outline),
                    ),
                    Text('${photo.comments.length}'),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Save to Collection',
                      onPressed: onSave,
                      icon: Icon(
                        photo.isSaved ? Icons.bookmark : Icons.bookmark_border,
                        color: HeritageColors.deepMaroon,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Download with Watermark',
                      onPressed: onDownload,
                      icon: const Icon(Icons.download_outlined, color: HeritageColors.deepMaroon),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
