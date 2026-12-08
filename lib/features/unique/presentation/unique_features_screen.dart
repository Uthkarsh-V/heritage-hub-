import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/heritage_theme.dart';
import '../../../core/widgets/heritage_patterns.dart';
import '../../../core/widgets/india_map_widget.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../photos/presentation/photos_controller.dart';

class UniqueFeaturesScreen extends ConsumerStatefulWidget {
  const UniqueFeaturesScreen({super.key, this.initialSection = 0});
  final int initialSection;

  @override
  ConsumerState<UniqueFeaturesScreen> createState() => _UniqueFeaturesScreenState();
}

class _UniqueFeaturesScreenState extends ConsumerState<UniqueFeaturesScreen> {
  int _selectedSpotIdx = 0;
  bool _arHistoricMode = true;
  bool _memoryRestored = true;
  String? _playingStoryId;

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(heritageRepositoryProvider);
    final spots = repo.getHeritageSpots();
    final trails = repo.getTrails();
    final artists = repo.getFolkArtists();
    final stories = repo.getAudioStories();
    final user = ref.watch(authControllerProvider).user;

    final currentSpot = spots[_selectedSpotIdx % spots.length];

    return DefaultTabController(
      length: 5,
      initialIndex: widget.initialSection.clamp(0, 4),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Heritage Experiences'),
          bottom: const TabBar(
            isScrollable: true,
            labelColor: HeritageColors.deepMaroon,
            indicatorColor: HeritageColors.saffron,
            tabs: [
              Tab(text: 'AR Time Travel'),
              Tab(text: 'Trails & Map'),
              Tab(text: 'Folk Artists'),
              Tab(text: 'Memory Vault'),
              Tab(text: 'Audio Stories'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // 1. AR Time Travel + Heritage Passport
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButtonFormField<int>(
                  value: _selectedSpotIdx,
                  decoration: const InputDecoration(labelText: 'Select Monument'),
                  items: List.generate(
                    spots.length,
                    (i) => DropdownMenuItem(value: i, child: Text(spots[i].name)),
                  ),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedSpotIdx = v);
                  },
                ),
                const SizedBox(height: 12),
                Container(
                  height: 230,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: LinearGradient(
                      colors: _arHistoricMode
                          ? [const Color(0xFF5D432C), const Color(0xFF2B1C10)]
                          : [HeritageColors.deepMaroon, HeritageColors.saffron],
                    ),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _arHistoricMode
                                    ? Icons.history_edu_rounded
                                    : Icons.temple_hindu_rounded,
                                size: 54,
                                color: HeritageColors.antiqueGold,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _arHistoricMode
                                    ? currentSpot.arYearLabel
                                    : '${currentSpot.name} — Present Day',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: HeritageColors.antiqueGold,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                currentSpot.arStory,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white, fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Switch(
                          value: _arHistoricMode,
                          onChanged: (v) => setState(() => _arHistoricMode = v),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Heritage Passport (${user?.passportStamps ?? 11} Stamps)',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        const Text('Collect 10 stamps to unlock the Heritage Explorer badge & voucher.'),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: List.generate(10, (i) {
                            final earned = i < (user?.passportStamps ?? 11);
                            return CircleAvatar(
                              backgroundColor: earned
                                  ? HeritageColors.deepMaroon
                                  : HeritageColors.warmIvory,
                              child: Icon(
                                earned ? Icons.verified : Icons.lock_outline,
                                size: 18,
                                color: earned
                                    ? HeritageColors.antiqueGold
                                    : HeritageColors.mutedUmber,
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // 2. Heritage Trails & Verified Heritage Spots Map
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                IndiaMapWidget(
                  height: 225,
                  pins: IndiaMapWidget.defaultCulturalPins,
                  selectedPinId: 'mysuru',
                  showSilkTrail: true,
                  onPinTap: (pin) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${pin.label} — ${pin.subtitle}')),
                    );
                  },
                ),
                const SizedBox(height: 14),
                Text('Walking Heritage Trails', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                ...trails.map(
                  (tr) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tr.title, style: Theme.of(context).textTheme.titleMedium),
                          Text('${tr.district} • ${tr.distanceKm} km • ${tr.durationLabel}',
                              style: const TextStyle(color: HeritageColors.saffron, fontSize: 12)),
                          const SizedBox(height: 6),
                          Text(tr.storySummary),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: tr.stops
                                .map((st) => Chip(
                                      visualDensity: VisualDensity.compact,
                                      label: Text(st, style: const TextStyle(fontSize: 11)),
                                    ))
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text('Verified Heritage Spots', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                ...spots.map(
                  (sp) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.account_balance, color: HeritageColors.deepMaroon),
                      title: Text(sp.name),
                      subtitle: Text('${sp.type} • ${sp.timings} • Entry ${sp.entryFee}'),
                      trailing: Text('★ ${sp.rating}'),
                    ),
                  ),
                ),
              ],
            ),

            // 3. Folk Artist Spotlight & Marketplace
            ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: artists.length,
              itemBuilder: (_, i) {
                final a = artists[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.name, style: Theme.of(context).textTheme.titleMedium),
                        Text('${a.artForm} • ${a.district}',
                            style: const TextStyle(color: HeritageColors.saffron)),
                        const SizedBox(height: 6),
                        Text(a.bio),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Ordered "${a.craftItem}" (₹${a.craftPriceInr})!'),
                                    ),
                                  );
                                },
                                child: Text('Buy Craft ₹${a.craftPriceInr}'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Booking inquiry sent to ${a.name} (₹${a.bookingFeeInr})'),
                                    ),
                                  );
                                },
                                child: const Text('Book Show'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            // 4. Memory Vault (AI-restored & colourised with label)
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Memory Vault', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                const Text(
                  'Preserve old family & regional heritage photos with transparent AI restoration.',
                ),
                const SizedBox(height: 12),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      SizedBox(
                        height: 200,
                        width: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            HeritageArtworkImage(
                              imageUrl: null,
                              fallbackIcon: Icons.photo_album_rounded,
                              accentColor: _memoryRestored
                                  ? HeritageColors.saffron
                                  : Colors.grey.shade700,
                              title: '1965 Mysuru Dasara Family Portrait',
                            ),
                            Positioned(
                              top: 10,
                              left: 10,
                              child: Chip(
                                backgroundColor: Colors.black87,
                                label: Text(
                                  _memoryRestored ? 'AI-Restored & Colourised' : 'Original B&W',
                                  style: const TextStyle(color: HeritageColors.antiqueGold, fontSize: 11),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SwitchListTile(
                        title: const Text('AI Restore & Colourise'),
                        subtitle: const Text('Always clearly marked with an "AI-restored" label'),
                        value: _memoryRestored,
                        onChanged: (v) => setState(() => _memoryRestored = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // 5. Audio Stories
            ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: stories.length,
              itemBuilder: (_, i) {
                final st = stories[i];
                final playing = _playingStoryId == st.id;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                setState(() => _playingStoryId = playing ? null : st.id);
                              },
                              icon: CircleAvatar(
                                backgroundColor: HeritageColors.deepMaroon,
                                child: Icon(
                                  playing ? Icons.pause : Icons.play_arrow,
                                  color: HeritageColors.antiqueGold,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(st.title, style: Theme.of(context).textTheme.titleMedium),
                                  Text('${st.place} • ${st.durationLabel}'),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(st.transcript, style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
