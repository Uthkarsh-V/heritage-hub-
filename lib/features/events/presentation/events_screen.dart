import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/india_regions.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/heritage_theme.dart';
import '../../../core/widgets/heritage_patterns.dart';
import '../../auth/presentation/auth_controller.dart';
import 'event_detail_screen.dart';
import 'events_controller.dart';

class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final lang = ref.watch(languageProvider);
    final eventsState = ref.watch(eventsControllerProvider);
    final userDistrict = ref.watch(authControllerProvider).user?.district ??
        ref.watch(onboardingProvider).district;

    final visibleEvents = eventsState.filteredEvents(userDistrict: userDistrict);
    final pendingCount = eventsState.pendingApprovalEvents.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('tab_events')),
        actions: [
          if (pendingCount > 0)
            TextButton.icon(
              onPressed: () => _openAdminApprovalSheet(context, ref),
              icon: const Icon(Icons.admin_panel_settings_outlined, size: 18),
              label: Text('Approve ($pendingCount)'),
            ),
          IconButton(
            tooltip: 'Create Event (Organiser)',
            onPressed: () => _openCreateEventSheet(context, ref),
            icon: const Icon(Icons.add_circle_outline, color: HeritageColors.deepMaroon),
          ),
        ],
      ),
      body: Column(
        children: [
          // State > District > Town Region Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _openRegionSheet(context, ref, eventsState),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: HeritageColors.gold.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.place_rounded, color: HeritageColors.saffron, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${eventsState.selectedState} › ${eventsState.selectedDistrict} › ${eventsState.selectedTown}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: HeritageColors.deepMaroon,
                        ),
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down),
                  ],
                ),
              ),
            ),
          ),

          // Filter Chips
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: EventFilter.values.map((f) {
                final selected = f == eventsState.filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      f.label,
                      style: TextStyle(
                        color: selected ? Colors.white : HeritageColors.charcoal,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    selected: selected,
                    selectedColor: HeritageColors.deepMaroon,
                    onSelected: (_) =>
                        ref.read(eventsControllerProvider.notifier).setFilter(f),
                  ),
                );
              }).toList(),
            ),
          ),

          Expanded(
            child: visibleEvents.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('No events match these filters.'),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () {
                            ref
                                .read(eventsControllerProvider.notifier)
                                .setFilter(EventFilter.all);
                            ref.read(eventsControllerProvider.notifier).setRegion(
                                  st: 'All',
                                  district: 'All',
                                  town: 'All',
                                );
                          },
                          child: const Text('Show All Events'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
                    itemCount: visibleEvents.length,
                    itemBuilder: (context, index) {
                      final event = visibleEvents[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => EventDetailScreen(eventId: event.id),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 78,
                                  height: 78,
                                  child: HeritageArtworkImage(
                                    imageUrl: event.imageUrl,
                                    fallbackIcon: event.isJathra
                                        ? Icons.festival_rounded
                                        : Icons.event_rounded,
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
                                          Chip(
                                            visualDensity: VisualDensity.compact,
                                            label: Text(
                                              event.eventType,
                                              style: const TextStyle(fontSize: 10.5),
                                            ),
                                          ),
                                          if (event.isLiveNow) ...[
                                            const SizedBox(width: 6),
                                            const Text(
                                              '● LIVE',
                                              style: TextStyle(
                                                color: HeritageColors.crimsonAlert,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        event.localizedTitle(lang.code),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context).textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${event.town}, ${event.district} • ${event.dateLabel}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(fontSize: 12),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Text(
                                            event.isFree
                                                ? s.t('free_entry')
                                                : '₹${event.entryFeeInr}',
                                            style: const TextStyle(
                                              color: HeritageColors.templeGreen,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 12,
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            '${event.goingCount} ${s.t('going')}',
                                            style: const TextStyle(
                                              fontSize: 12,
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
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _openRegionSheet(
    BuildContext context,
    WidgetRef ref,
    EventsState current,
  ) async {
    String st = current.selectedState;
    String dist = current.selectedDistrict;
    String town = current.selectedTown;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final states = ['All', ...IndiaRegions.stateDistricts.keys];
          final districts = st == 'All'
              ? ['All']
              : ['All', ...IndiaRegions.stateDistricts[st]!];
          final towns = dist == 'All'
              ? ['All']
              : ['All', ...(IndiaRegions.districtTowns[dist] ?? const <String>[])];

          return Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Region Filter (State › District › Town)',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: st,
                  decoration: const InputDecoration(labelText: 'State'),
                  items: states.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setModalState(() {
                      st = v;
                      dist = 'All';
                      town = 'All';
                    });
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: districts.contains(dist) ? dist : 'All',
                  decoration: const InputDecoration(labelText: 'District'),
                  items:
                      districts.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setModalState(() {
                      dist = v;
                      town = 'All';
                    });
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: towns.contains(town) ? town : 'All',
                  decoration: const InputDecoration(labelText: 'Town'),
                  items: towns.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => town = v);
                  },
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () {
                    ref.read(eventsControllerProvider.notifier).setRegion(
                          st: st,
                          district: dist,
                          town: town,
                        );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Apply Region'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openCreateEventSheet(BuildContext context, WidgetRef ref) async {
    final titleCtrl = TextEditingController();
    final venueCtrl = TextEditingController();
    final orgCtrl = TextEditingController(text: 'Local Heritage Samiti');
    final feeCtrl = TextEditingController(text: '0');
    String district = 'Mysuru';
    String eventType = 'Jathra / Jatre';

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
                Text('Create Cultural Event (Organiser)',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Event Title'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: eventType,
                  decoration: const InputDecoration(labelText: 'Event Type'),
                  items: const [
                    'Jathra / Jatre',
                    'Temple Festival',
                    'Folk Festival',
                    'Food Festival',
                    'Heritage Walk',
                    'Workshop',
                    'Concert',
                    'Exhibition',
                    'Fair',
                  ].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => eventType = v);
                  },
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
                TextField(
                  controller: venueCtrl,
                  decoration: const InputDecoration(labelText: 'Venue'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: feeCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Entry Fee INR (0 for free)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: orgCtrl,
                  decoration: const InputDecoration(labelText: 'Organiser Name'),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty || venueCtrl.text.trim().isEmpty) {
                      return;
                    }
                    ref.read(eventsControllerProvider.notifier).createEvent(
                          title: titleCtrl.text,
                          eventType: eventType,
                          district: district,
                          town: district,
                          venue: venueCtrl.text,
                          entryFeeInr: int.tryParse(feeCtrl.text.trim()) ?? 0,
                          organiserName: orgCtrl.text,
                        );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Submitted for Admin Approval! Tap Approve in top bar to publish.'),
                      ),
                    );
                  },
                  child: const Text('Submit Event for Approval'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    titleCtrl.dispose();
    venueCtrl.dispose();
    orgCtrl.dispose();
    feeCtrl.dispose();
  }

  Future<void> _openAdminApprovalSheet(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final pending = ref.watch(eventsControllerProvider).pendingApprovalEvents;
          return Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Admin Event Approval Queue',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                if (pending.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('All submitted events are approved and live!'),
                  )
                else
                  ...pending.map(
                    (e) => ListTile(
                      title: Text(e.title),
                      subtitle: Text('${e.organiserName} • ${e.district}'),
                      trailing: ElevatedButton(
                        onPressed: () => ref
                            .read(eventsControllerProvider.notifier)
                            .approveEvent(e.id),
                        child: const Text('Approve'),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
