import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/heritage_theme.dart';
import '../../auth/presentation/auth_controller.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final lang = ref.watch(languageProvider);
    final list = ref.watch(heritageRepositoryProvider).getNotifications();

    return Scaffold(
      appBar: AppBar(title: Text(s.t('notifications'))),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = list[index];
          final icon = item.category == 'event'
              ? Icons.festival_rounded
              : item.category == 'contest'
                  ? Icons.emoji_events_rounded
                  : Icons.groups_rounded;

          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: CircleAvatar(
                backgroundColor: HeritageColors.warmIvory,
                child: Icon(icon, color: HeritageColors.deepMaroon),
              ),
              title: Text(
                item.localizedTitle(lang.code),
                style: TextStyle(
                  fontWeight: item.isRead ? FontWeight.w500 : FontWeight.w700,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('${item.body}\n${item.timeAgo}'),
              ),
              isThreeLine: true,
            ),
          );
        },
      ),
    );
  }
}
