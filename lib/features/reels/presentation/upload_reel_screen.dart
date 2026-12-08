import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/india_regions.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/heritage_theme.dart';
import '../../auth/presentation/auth_controller.dart';
import 'reels_controller.dart';

class UploadReelScreen extends ConsumerStatefulWidget {
  const UploadReelScreen({super.key});

  @override
  ConsumerState<UploadReelScreen> createState() => _UploadReelScreenState();
}

class _UploadReelScreenState extends ConsumerState<UploadReelScreen> {
  final _titleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _hashtagsCtrl = TextEditingController(text: '#MyJathra #FolkDanceChallenge');

  String _category = IndiaRegions.reelCategories.first;
  String _language = 'kn';
  String _district = 'Mysuru';
  double _duration = 35;
  String _sound = 'Traditional Dollu Rhythm - Mysuru Troupe';

  static const _sounds = [
    'Traditional Dollu Rhythm - Mysuru Troupe',
    'Nadaswaram & Thavil Live',
    'Chande & Maddale Beats',
    'Purandara Dasa Flute Instrumental',
    'Original Cultural Audio',
  ];

  @override
  void initState() {
    super.initState();
    final auth = ref.read(authControllerProvider);
    final onboarding = ref.read(onboardingProvider);
    _district = auth.user?.district ?? onboarding.district;
    _language = ref.read(languageProvider).code;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _locationCtrl.dispose();
    _hashtagsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final districts = IndiaRegions.stateDistricts['Karnataka']!;

    return Scaffold(
      appBar: AppBar(title: Text(s.t('upload_reel'))),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          // Simulated video clip selector card
          Container(
            height: 150,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [HeritageColors.royalMaroon, HeritageColors.saffron],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.video_call_rounded,
                  size: 46,
                  color: HeritageColors.antiqueGold,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Vertical Heritage Reel (15–90 sec)',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Selected clip duration: ${_duration.round()}s • Ready for Firebase Storage',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(
              labelText: 'Reel Title',
              hintText: 'e.g. Evening Aarti & Folk Drums at Temple Car Street',
              prefixIcon: Icon(Icons.title),
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _locationCtrl,
            decoration: const InputDecoration(
              labelText: 'Location / Temple / Venue',
              hintText: 'e.g. Mysuru Palace Courtyard',
              prefixIcon: Icon(Icons.place_outlined),
            ),
          ),
          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            value: districts.contains(_district) ? _district : districts.first,
            decoration: const InputDecoration(
              labelText: 'District',
              prefixIcon: Icon(Icons.map_outlined),
            ),
            items: districts
                .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _district = v);
            },
          ),
          const SizedBox(height: 14),

          Text('Category', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: IndiaRegions.reelCategories.map((c) {
              final selected = c == _category;
              return ChoiceChip(
                label: Text(
                  c,
                  style: TextStyle(
                    color: selected ? Colors.white : HeritageColors.charcoal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                selected: selected,
                selectedColor: HeritageColors.deepMaroon,
                onSelected: (_) => setState(() => _category = c),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          DropdownButtonFormField<String>(
            value: _language,
            decoration: const InputDecoration(
              labelText: 'Reel Language',
              prefixIcon: Icon(Icons.translate),
            ),
            items: const [
              DropdownMenuItem(value: 'kn', child: Text('ಕನ್ನಡ (Kannada)')),
              DropdownMenuItem(value: 'en', child: Text('English')),
              DropdownMenuItem(value: 'hi', child: Text('हिन्दी (Hindi)')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _language = v);
            },
          ),
          const SizedBox(height: 14),

          DropdownButtonFormField<String>(
            value: _sound,
            decoration: const InputDecoration(
              labelText: 'Trending Cultural Sound',
              prefixIcon: Icon(Icons.music_note),
            ),
            items: _sounds
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _sound = v);
            },
          ),
          const SizedBox(height: 14),

          Text(
            'Duration: ${_duration.round()} seconds (15–90s)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Slider(
            value: _duration,
            min: 15,
            max: 90,
            divisions: 15,
            activeColor: HeritageColors.deepMaroon,
            label: '${_duration.round()}s',
            onChanged: (v) => setState(() => _duration = v),
          ),
          const SizedBox(height: 8),

          TextField(
            controller: _hashtagsCtrl,
            decoration: const InputDecoration(
              labelText: 'Hashtags & Challenges',
              prefixIcon: Icon(Icons.tag),
            ),
          ),
          const SizedBox(height: 20),

          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: HeritageColors.saffron,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            onPressed: _publish,
            icon: const Icon(Icons.publish_rounded),
            label: const Text('Publish Reel (+10 pts)'),
          ),
        ],
      ),
    );
  }

  void _publish() {
    if (_titleCtrl.text.trim().isEmpty || _locationCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title and location.')),
      );
      return;
    }

    final tags = _hashtagsCtrl.text
        .split(RegExp(r'\s+'))
        .where((t) => t.trim().isNotEmpty)
        .map((t) => t.startsWith('#') ? t : '#$t')
        .toList();

    ref.read(reelsControllerProvider.notifier).uploadReel(
          title: _titleCtrl.text,
          location: _locationCtrl.text,
          district: _district,
          category: _category,
          languageCode: _language,
          durationSeconds: _duration.round(),
          hashtags: tags,
          soundName: _sound,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Reel published! +10 pts added to your Heritage score.'),
      ),
    );
    Navigator.of(context).pop(true);
  }
}
