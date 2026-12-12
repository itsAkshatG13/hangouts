import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/hangout.dart';

/// Data layer. Swap the implementation (shared_preferences, Hive, API...)
/// without touching view models or views.
abstract interface class HangoutRepository {
  List<Hangout> loadAll();
  void saveAll(List<Hangout> hangouts);
}

class InMemoryHangoutRepository implements HangoutRepository {
  List<Hangout>? _items;

  @override
  List<Hangout> loadAll() => _items ??= _seed();

  @override
  void saveAll(List<Hangout> hangouts) => _items = List.of(hangouts);

  List<Hangout> _seed() {
    final now = DateTime.now();
    return [
      Hangout(
        id: 's1',
        title: 'Board games night',
        place: 'Cafe Meeple',
        startTime: now.add(const Duration(minutes: 45)),
        maxPeople: 6,
        attendees: {'u1', 'u2', 'u3'},
      ),
      Hangout(
        id: 's2',
        title: 'Evening 5k run',
        place: 'Central Park, north gate',
        startTime: now.add(const Duration(hours: 2)),
        maxPeople: 4,
        attendees: {'u1', 'u2', 'u3', 'u4'}, // already full
      ),
      Hangout(
        id: 's3',
        title: 'Chai & chill',
        place: 'Sector 18 tea stall',
        startTime: now.add(const Duration(hours: 4)),
        maxPeople: 5,
        attendees: {'u1'},
      ),
    ];
  }
}

final hangoutRepositoryProvider =
    Provider<HangoutRepository>((ref) => InMemoryHangoutRepository());
