import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/cultural_models.dart';
import '../../auth/presentation/auth_controller.dart';

enum EventFilter {
  all('All'),
  today('Today'),
  thisWeekend('This Weekend'),
  thisMonth('This Month'),
  freeEntry('Free Entry'),
  nearMe('Near Me'),
  jathraOnly('Jathra Only');

  const EventFilter(this.label);
  final String label;
}

class EventsState {
  const EventsState({
    required this.events,
    this.filter = EventFilter.all,
    this.selectedState = 'All',
    this.selectedDistrict = 'All',
    this.selectedTown = 'All',
    this.reminderEventIds = const {},
    this.reportedIds = const {},
  });

  final List<HeritageEvent> events;
  final EventFilter filter;
  final String selectedState;
  final String selectedDistrict;
  final String selectedTown;
  final Set<String> reminderEventIds;
  final Set<String> reportedIds;

  EventsState copyWith({
    List<HeritageEvent>? events,
    EventFilter? filter,
    String? selectedState,
    String? selectedDistrict,
    String? selectedTown,
    Set<String>? reminderEventIds,
    Set<String>? reportedIds,
  }) {
    return EventsState(
      events: events ?? this.events,
      filter: filter ?? this.filter,
      selectedState: selectedState ?? this.selectedState,
      selectedDistrict: selectedDistrict ?? this.selectedDistrict,
      selectedTown: selectedTown ?? this.selectedTown,
      reminderEventIds: reminderEventIds ?? this.reminderEventIds,
      reportedIds: reportedIds ?? this.reportedIds,
    );
  }

  List<HeritageEvent> get pendingApprovalEvents =>
      events.where((e) => !e.isApproved).toList();

  List<HeritageEvent> filteredEvents({required String userDistrict}) {
    final now = DateTime.now();
    return events.where((e) {
      if (!e.isApproved || reportedIds.contains(e.id)) return false;
      if (selectedState != 'All' && e.state != selectedState) return false;
      if (selectedDistrict != 'All' && e.district != selectedDistrict) return false;
      if (selectedTown != 'All' && e.town != selectedTown) return false;

      switch (filter) {
        case EventFilter.all:
          return true;
        case EventFilter.today:
          return e.startDate.year == now.year &&
              e.startDate.month == now.month &&
              e.startDate.day == now.day;
        case EventFilter.thisWeekend:
          final diff = e.startDate.difference(now).inDays;
          return diff >= 0 && diff <= 5;
        case EventFilter.thisMonth:
          final diff = e.startDate.difference(now).inDays;
          return diff >= 0 && diff <= 30;
        case EventFilter.freeEntry:
          return e.isFree;
        case EventFilter.nearMe:
          return e.district == userDistrict;
        case EventFilter.jathraOnly:
          return e.isJathra || e.eventType.toLowerCase().contains('jathra');
      }
    }).toList();
  }
}

class EventsController extends StateNotifier<EventsState> {
  EventsController(this._ref)
      : super(
          EventsState(
            events: _ref.read(heritageRepositoryProvider).getEvents(),
          ),
        );

  final Ref _ref;

  void setFilter(EventFilter filter) => state = state.copyWith(filter: filter);

  void setRegion({String? st, String? district, String? town}) {
    state = state.copyWith(
      selectedState: st ?? state.selectedState,
      selectedDistrict: district ?? state.selectedDistrict,
      selectedTown: town ?? state.selectedTown,
    );
  }

  void toggleGoing(String eventId) {
    state = state.copyWith(
      events: state.events.map((e) {
        if (e.id != eventId) return e;
        final next = !e.isUserGoing;
        return e.copyWith(
          isUserGoing: next,
          goingCount: next ? e.goingCount + 1 : e.goingCount - 1,
        );
      }).toList(),
    );
  }

  void bookTicket(String eventId) {
    state = state.copyWith(
      events: state.events.map((e) {
        if (e.id != eventId) return e;
        return e.copyWith(
          isUserGoing: true,
          goingCount: e.isUserGoing ? e.goingCount : e.goingCount + 1,
          ticketsBooked: e.ticketsBooked + 1,
        );
      }).toList(),
    );
  }

  void toggleReminder(String eventId) {
    final next = {...state.reminderEventIds};
    if (next.contains(eventId)) {
      next.remove(eventId);
    } else {
      next.add(eventId);
    }
    state = state.copyWith(reminderEventIds: next);
  }

  int checkIn(String eventId, {bool broughtFriend = false}) {
    final target = state.events.firstWhere((e) => e.id == eventId);
    if (target.isCheckedIn) return 0;

    final earned = 50 + (broughtFriend ? 30 : 0);
    state = state.copyWith(
      events: state.events.map((e) {
        if (e.id != eventId) return e;
        return e.copyWith(isCheckedIn: true, isUserGoing: true);
      }).toList(),
    );
    _ref.read(authControllerProvider.notifier).awardPoints(earned);
    _ref.read(authControllerProvider.notifier).addPassportStamp();
    return earned;
  }

  void postLiveUpdate(String eventId, String updateText) {
    final clean = updateText.trim();
    if (clean.isEmpty) return;
    state = state.copyWith(
      events: state.events.map((e) {
        if (e.id != eventId) return e;
        return e.copyWith(liveUpdates: [clean, ...e.liveUpdates]);
      }).toList(),
    );
  }

  void createEvent({
    required String title,
    required String eventType,
    required String district,
    required String town,
    required String venue,
    required int entryFeeInr,
    required String organiserName,
  }) {
    final newEvent = HeritageEvent(
      id: 'e_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      titleKn: title.trim(),
      titleHi: title.trim(),
      eventType: eventType,
      state: 'Karnataka',
      district: district,
      town: town,
      venue: venue.trim(),
      dateLabel: 'Upcoming • 5:00 PM',
      startDate: DateTime.now().add(const Duration(days: 3)),
      entryFeeInr: entryFeeInr,
      organiserName: organiserName.trim(),
      organiserPhone: '+91 98450 00000',
      isVerifiedOrganiser: true,
      highlights: const ['Community Heritage Event', 'QR Check-in +50 pts'],
      goingCount: 1,
      latitude: 12.3052,
      longitude: 76.6552,
      isJathra: eventType.toLowerCase().contains('jathra'),
      isApproved: false, // Requires admin approval
    );
    state = state.copyWith(events: [newEvent, ...state.events]);
  }

  void approveEvent(String eventId) {
    state = state.copyWith(
      events: state.events.map((e) {
        if (e.id != eventId) return e;
        return e.copyWith(isApproved: true);
      }).toList(),
    );
  }

  void reportEvent(String eventId) {
    state = state.copyWith(reportedIds: {...state.reportedIds, eventId});
  }
}

final eventsControllerProvider =
    StateNotifierProvider<EventsController, EventsState>((ref) {
  return EventsController(ref);
});
