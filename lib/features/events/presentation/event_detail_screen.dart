import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/heritage_theme.dart';
import '../../../core/widgets/heritage_patterns.dart';
import '../../../data/models/cultural_models.dart';
import 'events_controller.dart';

class EventDetailScreen extends ConsumerStatefulWidget {
  const EventDetailScreen({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen> {
  final _liveUpdateCtrl = TextEditingController();

  @override
  void dispose() {
    _liveUpdateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final eventsState = ref.watch(eventsControllerProvider);
    final event = eventsState.events.firstWhere((e) => e.id == widget.eventId);
    final hasReminder = eventsState.reminderEventIds.contains(event.id);
    final daysUntil = event.startDate.difference(DateTime.now()).inDays;
    final countdown = daysUntil <= 0 ? 'Happening Today!' : 'Starts in $daysUntil days';

    return Scaffold(
      appBar: AppBar(
        title: Text(event.eventType),
        actions: [
          IconButton(
            tooltip: hasReminder ? 'Reminder Set' : 'Set Reminder',
            onPressed: () {
              ref.read(eventsControllerProvider.notifier).toggleReminder(event.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    hasReminder ? 'Reminder removed' : 'Event reminder scheduled!',
                  ),
                ),
              );
            },
            icon: Icon(
              hasReminder ? Icons.notifications_active : Icons.notifications_none,
              color: HeritageColors.saffron,
            ),
          ),
          IconButton(
            tooltip: 'Report Event',
            onPressed: () {
              ref.read(eventsControllerProvider.notifier).reportEvent(event.id);
              Navigator.pop(context);
            },
            icon: const Icon(Icons.flag_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          SizedBox(
            height: 190,
            child: Stack(
              fit: StackFit.expand,
              children: [
                HeritageArtworkImage(
                  imageUrl: event.imageUrl,
                  fallbackIcon: Icons.festival_rounded,
                  accentColor: HeritageColors.deepMaroon,
                  title: event.localizedTitle(lang.code),
                  borderRadius: BorderRadius.circular(20),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: HeritageColors.royalMaroon.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      countdown,
                      style: const TextStyle(
                        color: HeritageColors.antiqueGold,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            event.localizedTitle(lang.code),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.calendar_today, size: 16, color: HeritageColors.saffron),
              const SizedBox(width: 6),
              Text(event.dateLabel, style: const TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              Chip(
                label: Text(
                  event.isFree ? 'Free Entry' : 'Entry: ₹${event.entryFeeInr}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Venue + Map Card
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: HeritageColors.warmIvory,
                child: Icon(Icons.map_rounded, color: HeritageColors.deepMaroon),
              ),
              title: Text(event.venue, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(
                '${event.town}, ${event.district}, ${event.state} • GPS (${event.latitude.toStringAsFixed(3)}, ${event.longitude.toStringAsFixed(3)})',
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Friends & Squad Going + RSVP / Ticket
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.groups, color: HeritageColors.deepMaroon),
                      const SizedBox(width: 8),
                      Text(
                        '${event.goingCount} Going • Kavya & Ananya from your squad',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => ref
                              .read(eventsControllerProvider.notifier)
                              .toggleGoing(event.id),
                          icon: Icon(
                            event.isUserGoing
                                ? Icons.check_circle
                                : Icons.star_border_rounded,
                          ),
                          label: Text(event.isUserGoing ? 'Going' : 'Interested'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ref
                                .read(eventsControllerProvider.notifier)
                                .bookTicket(event.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  event.isFree
                                      ? 'Free Pass RSVP confirmed!'
                                      : 'Ticket booked (₹${event.entryFeeInr})!',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.confirmation_number_outlined),
                          label: Text(event.isFree ? 'Free Pass' : 'Book Ticket'),
                        ),
                      ),
                    ],
                  ),
                  if (event.ticketsBooked > 0) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Your Passes Booked: ${event.ticketsBooked}',
                      style: const TextStyle(
                        color: HeritageColors.templeGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Highlights & Schedule
          Text('Highlights', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: event.highlights.map((h) => Chip(label: Text(h))).toList(),
          ),
          const SizedBox(height: 14),
          Text('Schedule', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          ...event.schedule.map(
            (slot) => ListTile(
              dense: true,
              leading: const Icon(Icons.schedule, size: 18, color: HeritageColors.saffron),
              title: Text(slot),
            ),
          ),
          const SizedBox(height: 10),

          // Organiser Contact
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: HeritageColors.deepMaroon,
                child: Icon(Icons.verified_user, color: HeritageColors.antiqueGold),
              ),
              title: Row(
                children: [
                  Flexible(child: Text(event.organiserName)),
                  if (event.isVerifiedOrganiser) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.verified, size: 16, color: HeritageColors.templeGreen),
                  ],
                ],
              ),
              subtitle: Text('Contact: ${event.organiserPhone}'),
            ),
          ),
          const SizedBox(height: 16),

          // Live Jathra Updates
          Text('Live Jathra Updates', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...event.liveUpdates.map(
            (u) => Card(
              child: ListTile(
                dense: true,
                leading: const Icon(Icons.campaign, color: HeritageColors.saffron),
                title: Text(u),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _liveUpdateCtrl,
                  decoration: const InputDecoration(hintText: 'Post live crowd/aarti update...'),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  ref
                      .read(eventsControllerProvider.notifier)
                      .postLiveUpdate(event.id, _liveUpdateCtrl.text);
                  _liveUpdateCtrl.clear();
                },
                child: const Icon(Icons.send),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  event.isCheckedIn ? HeritageColors.templeGreen : HeritageColors.saffron,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: event.isCheckedIn
                ? null
                : () => _openCheckInModal(context, event),
            icon: Icon(
              event.isCheckedIn ? Icons.verified : Icons.qr_code_scanner_rounded,
            ),
            label: Text(
              event.isCheckedIn
                  ? 'Checked In • Stamp Collected!'
                  : 'GPS / QR Check-In (+50 pts)',
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openCheckInModal(BuildContext context, HeritageEvent event) async {
    bool withFriend = false;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Verified Event Check-In'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: HeritageColors.warmIvory,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.qr_code_2_rounded, size: 78, color: HeritageColors.deepMaroon),
                    const SizedBox(height: 6),
                    Text(
                      'GPS Verified near ${event.venue}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Brought a friend / Squad member (+30 bonus pts)'),
                value: withFriend,
                onChanged: (v) => setDialogState(() => withFriend = v ?? false),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final earned = ref
                    .read(eventsControllerProvider.notifier)
                    .checkIn(event.id, broughtFriend: withFriend);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Checked in! +$earned pts & 1 Heritage Passport stamp added!'),
                  ),
                );
              },
              child: const Text('Confirm Check-In'),
            ),
          ],
        ),
      ),
    );
  }
}
