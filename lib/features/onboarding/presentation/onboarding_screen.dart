import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/india_regions.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/heritage_theme.dart';
import '../../../core/widgets/heritage_patterns.dart';
import '../../auth/presentation/auth_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final currentLang = ref.watch(languageProvider);
    final s = ref.watch(stringsProvider);
    final prefs = ref.watch(onboardingProvider);
    final districts = IndiaRegions.stateDistricts[prefs.state] ?? const ['Mysuru'];

    return Scaffold(
      body: HeritagePatternBackdrop(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.temple_hindu_rounded, color: HeritageColors.deepMaroon),
                    const SizedBox(width: 8),
                    Text(
                      s.t('app_name'),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: HeritageColors.deepMaroon,
                          ),
                    ),
                    const Spacer(),
                    Text(
                      '${_step + 1} / 3',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: HeritageColors.saffron,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                LinearProgressIndicator(
                  value: (_step + 1) / 3,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(10),
                  backgroundColor: HeritageColors.warmIvory,
                  color: HeritageColors.saffron,
                ),
                const SizedBox(height: 26),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: _step == 0
                        ? _buildLanguageStep(currentLang, s)
                        : _step == 1
                            ? _buildRegionStep(prefs, districts, s)
                            : _buildInterestsStep(prefs, s),
                  ),
                ),
                Row(
                  children: [
                    if (_step > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _step--),
                          child: const Text('Back'),
                        ),
                      ),
                    if (_step > 0) const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (_step < 2) {
                            setState(() => _step++);
                          } else {
                            await ref
                                .read(onboardingProvider.notifier)
                                .completeOnboarding();
                            if (context.mounted) {
                              context.go('/login');
                            }
                          }
                        },
                        child: Text(
                          _step < 2 ? s.t('continue_btn') : s.t('get_started'),
                        ),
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

  Widget _buildLanguageStep(AppLanguage currentLang, AppStrings s) {
    return ListView(
      key: const ValueKey('lang_step'),
      children: [
        Text(
          s.t('choose_language'),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          s.t('kn_default_note'),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 22),
        ...AppLanguage.values.map((lang) {
          final selected = lang == currentLang;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => ref.read(languageProvider.notifier).setLanguage(lang),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: selected ? HeritageColors.deepMaroon : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: selected ? HeritageColors.gold : const Color(0xFFE5D4B8),
                    width: selected ? 1.8 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: selected
                          ? HeritageColors.antiqueGold
                          : HeritageColors.warmIvory,
                      child: Text(
                        lang.code.toUpperCase(),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: selected
                              ? HeritageColors.royalMaroon
                              : HeritageColors.deepMaroon,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lang.nativeName,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: selected ? Colors.white : HeritageColors.charcoal,
                            ),
                          ),
                          Text(
                            lang.englishName,
                            style: TextStyle(
                              fontSize: 13,
                              color: selected
                                  ? HeritageColors.antiqueGold
                                  : HeritageColors.mutedUmber,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      selected ? Icons.check_circle : Icons.circle_outlined,
                      color: selected ? HeritageColors.antiqueGold : HeritageColors.mutedUmber,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildRegionStep(
    OnboardingPreferences prefs,
    List<String> districts,
    AppStrings s,
  ) {
    return ListView(
      key: const ValueKey('region_step'),
      children: [
        Text(
          s.t('choose_region'),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 18),
        DropdownButtonFormField<String>(
          value: prefs.state,
          decoration: const InputDecoration(
            labelText: 'State / ರಾಜ್ಯ / राज्य',
            prefixIcon: Icon(Icons.map_outlined),
          ),
          items: IndiaRegions.stateDistricts.keys
              .map((st) => DropdownMenuItem(value: st, child: Text(st)))
              .toList(),
          onChanged: (val) {
            if (val == null) return;
            final firstDist = IndiaRegions.stateDistricts[val]!.first;
            ref
                .read(onboardingProvider.notifier)
                .setRegion(selectedState: val, district: firstDist);
            if (val == 'Karnataka') {
              ref.read(languageProvider.notifier).setLanguage(AppLanguage.kn);
            }
          },
        ),
        const SizedBox(height: 18),
        Text(
          'District / ಜಿಲ್ಲೆ',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: districts.map((d) {
            final selected = d == prefs.district;
            return ChoiceChip(
              label: Text(
                d,
                style: TextStyle(
                  color: selected ? Colors.white : HeritageColors.charcoal,
                  fontWeight: FontWeight.w600,
                ),
              ),
              selected: selected,
              selectedColor: HeritageColors.deepMaroon,
              onSelected: (_) {
                ref.read(onboardingProvider.notifier).setRegion(
                      selectedState: prefs.state,
                      district: d,
                    );
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildInterestsStep(OnboardingPreferences prefs, AppStrings s) {
    return ListView(
      key: const ValueKey('interest_step'),
      children: [
        Text(
          s.t('choose_interests'),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: IndiaRegions.culturalInterests.map((item) {
            final selected = prefs.interests.contains(item);
            return FilterChip(
              label: Text(
                item,
                style: TextStyle(
                  color: selected ? Colors.white : HeritageColors.charcoal,
                  fontWeight: FontWeight.w600,
                ),
              ),
              selected: selected,
              checkmarkColor: HeritageColors.antiqueGold,
              selectedColor: HeritageColors.deepMaroon,
              onSelected: (_) =>
                  ref.read(onboardingProvider.notifier).toggleInterest(item),
            );
          }).toList(),
        ),
      ],
    );
  }
}
