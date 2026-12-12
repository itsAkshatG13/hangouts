import '../core/config.dart';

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

  factory Hangout.create({
    required String title,
    required String place,
    required DateTime startTime,
    required int maxPeople,
  }) => Hangout(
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

  Hangout? join() =>
      canJoin ? copyWith(attendees: {...attendees, kCurrentUserId}) : null;

  Hangout? leave() => hasJoined
      ? copyWith(attendees: {...attendees}..remove(kCurrentUserId))
      : null;

  Hangout copyWith({
    String? id,
    String? title,
    String? place,
    DateTime? startTime,
    int? maxPeople,
    Set<String>? attendees,
  }) => Hangout(
    id: id ?? this.id,
    title: title ?? this.title,
    place: place ?? this.place,
    startTime: startTime ?? this.startTime,
    maxPeople: maxPeople ?? this.maxPeople,
    attendees: attendees ?? Set<String>.of(this.attendees),
  );
}
