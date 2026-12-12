import 'package:flutter_test/flutter_test.dart';
import 'package:hangouts/core/config.dart';
import 'package:hangouts/models/hangout.dart';

void main() {
  test('creates a new hangout with the creator joined', () {
    final hangout = Hangout.create(
      title: 'Board games',
      place: 'Cafe',
      startTime: DateTime(2026, 12, 13, 18),
      maxPeople: 4,
    );

    expect(hangout.title, 'Board games');
    expect(hangout.place, 'Cafe');
    expect(hangout.maxPeople, 4);
    expect(hangout.attendees, {kCurrentUserId});
  });

  test('clicking join on a hangout should add the current user to it', () {
    final hangout = Hangout(
      id: 'hangout-1',
      title: 'Coffee',
      place: 'Cafe',
      startTime: DateTime(2026, 12, 13, 18),
      maxPeople: 3,
      attendees: {'another-user'},
    );

    final joined = hangout.join();

    expect(joined?.attendees, {'another-user', kCurrentUserId});
    expect(hangout.attendees, {'another-user'});
  });
}
