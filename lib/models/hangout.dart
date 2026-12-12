import '../core/config.dart';

/// Model: plain data + domain rules. No Flutter, no Riverpod.
class Hangout {
  final String id;
  final String title;
  final String place;
  final DateTime startTime;
  final int maxPeople;
  final Set<String> attendees;

  const Hangout({
    required this.id,
    required this.title,
    required this.place,
    required this.startTime,
    required this.maxPeople,
    required this.attendees,
  });

  /// A new hangout; the creator joins automatically.
  factory Hangout.create({
    required String title,
    required String place,
    required DateTime startTime,
    required int maxPeople,
  }) =>
      Hangout(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        place: place,
        startTime: startTime,
        maxPeople: maxPeople,
        attendees: {kCurrentUserId},
      );

  int get spotsLeft => maxPeople - attendees.length;
  bool get isFull => spotsLeft <= 0;
  bool get hasJoined => attendees.contains(kCurrentUserId);
  bool get canJoin => !isFull && !hasJoined;
  DateTime get expiresAt => startTime.add(kHangoutDuration);

  bool isVisibleAt(DateTime now) =>
      expiresAt.isAfter(now) && startTime.isBefore(now.add(kFeedWindow));

  /// Returns the updated hangout, or null if joining isn't allowed (full / already in).
  Hangout? join() => canJoin ? _withAttendees({...attendees, kCurrentUserId}) : null;

  /// Returns the updated hangout, or null if the user isn't in it.
  Hangout? leave() =>
      hasJoined ? _withAttendees({...attendees}..remove(kCurrentUserId)) : null;

  Hangout _withAttendees(Set<String> a) => Hangout(
        id: id,
        title: title,
        place: place,
        startTime: startTime,
        maxPeople: maxPeople,
        attendees: a,
      );
}
