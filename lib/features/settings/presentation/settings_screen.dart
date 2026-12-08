import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/heritage_theme.dart';
import '../../../data/services/firebase_bootstrap.dart';
import '../../auth/presentation/auth_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final lang = ref.watch(languageProvider);
    final isDark = ref.watch(darkModeProvider);
    final offline = ref.watch(offlineModeProvider);
    final user = ref.watch(authControllerProvider).user;

    return Scaffold(
      appBar: AppBar(title: Text(s.t('settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (user != null)
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: HeritageColors.deepMaroon,
                  child: Icon(Icons.person, color: HeritageColors.antiqueGold),
                ),
                title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${user.handle} • ${user.district}, ${user.state}'),
                trailing: Chip(label: Text('${user.points} pts')),
              ),
            ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.translate, color: HeritageColors.deepMaroon),
                  title: Text(s.t('language')),
                  subtitle: Text(lang.nativeName),
                  trailing: DropdownButton<AppLanguage>(
                    value: lang,
                    underline: const SizedBox.shrink(),
                    items: AppLanguage.values
                        .map(
                          (l) => DropdownMenuItem(
                            value: l,
                            child: Text(l.nativeName),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        ref.read(languageProvider.notifier).setLanguage(val);
                      }
                    },
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined, color: HeritageColors.deepMaroon),
                  title: Text(s.t('dark_mode')),
                  value: isDark,
                  onChanged: (v) => ref.read(darkModeProvider.notifier).state = v,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.offline_pin_outlined, color: HeritageColors.deepMaroon),
                  title: Text(s.t('offline_mode')),
                  subtitle: const Text('Cache jathras, trails & bazaar map for low network'),
                  value: offline,
                  onChanged: (v) => ref.read(offlineModeProvider.notifier).state = v,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(
                FirebaseBootstrap.isLiveFirebase ? Icons.cloud_done : Icons.layers_outlined,
                color: HeritageColors.templeGreen,
              ),
              title: const Text('Backend & Bot Status'),
              subtitle: Text(
                FirebaseBootstrap.isLiveFirebase
                    ? 'Firebase Live Connected • Botpress Ready'
                    : 'Demo Mode Active (Add google-services.json for Live Firebase)',
              ),
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).signOut();
              if (context.mounted) context.go('/login');
            },
            icon: const Icon(Icons.logout),
            label: Text(s.t('sign_out')),
          ),
        ],
      ),
    );
  }
}
