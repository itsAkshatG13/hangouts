import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config.dart';
import 'feed_view_model.dart';

/// Form state + validation for the "new hangout" sheet.
class CreateHangoutState {
  final String title;
  final String place;
  final String maxPeople;
  final int hour;
  final int minute;
  final bool showErrors;

  const CreateHangoutState({
    required this.title,
    required this.place,
    required this.maxPeople,
    required this.hour,
    required this.minute,
    this.showErrors = false,
  });

  /// The picked time today, or tomorrow if it has already passed.
  DateTime get startTime {
    final now = DateTime.now();
    var s = DateTime(now.year, now.month, now.day, hour, minute);
    if (!s.isAfter(now)) s = s.add(const Duration(days: 1));
    return s;
  }

  int? get maxValue => int.tryParse(maxPeople.trim());

  bool get _titleOk => title.trim().isNotEmpty;
  bool get _placeOk => place.trim().isNotEmpty;
  bool get _maxOk {
    final n = maxValue;
    return n != null && n >= kMinPeople && n <= kMaxPeople;
  }

  bool get _timeOk => startTime.isBefore(DateTime.now().add(kFeedWindow));

  bool get isValid => _titleOk && _placeOk && _maxOk && _timeOk;

  String? get titleError => showErrors && !_titleOk ? 'Required' : null;
  String? get placeError => showErrors && !_placeOk ? 'Required' : null;
  String? get maxError =>
      showErrors && !_maxOk ? 'Enter $kMinPeople–$kMaxPeople' : null;
  String? get timeError => showErrors && !_timeOk
      ? 'Pick a time within the next ${kFeedWindow.inHours} hours'
      : null;

  CreateHangoutState copyWith({
    String? title,
    String? place,
    String? maxPeople,
    int? hour,
    int? minute,
    bool? showErrors,
  }) =>
      CreateHangoutState(
        title: title ?? this.title,
        place: place ?? this.place,
        maxPeople: maxPeople ?? this.maxPeople,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        showErrors: showErrors ?? this.showErrors,
      );
}

class CreateHangoutViewModel extends Notifier<CreateHangoutState> {
  @override
  CreateHangoutState build() {
    final t = DateTime.now().add(const Duration(hours: 1));
    return CreateHangoutState(
      title: '',
      place: '',
      maxPeople: '6',
      hour: t.hour,
      minute: t.minute,
    );
  }

  void setTitle(String v) => state = state.copyWith(title: v);
  void setPlace(String v) => state = state.copyWith(place: v);
  void setMaxPeople(String v) => state = state.copyWith(maxPeople: v);
  void setTime(int hour, int minute) =>
      state = state.copyWith(hour: hour, minute: minute);

  /// Returns true if the hangout was created.
  bool submit() {
    state = state.copyWith(showErrors: true);
    if (!state.isValid) return false;

    ref.read(feedViewModelProvider.notifier).create(
          title: state.title.trim(),
          place: state.place.trim(),
          startTime: state.startTime,
          maxPeople: state.maxValue!,
        );
    return true;
  }
}

final createHangoutViewModelProvider =
    NotifierProvider<CreateHangoutViewModel, CreateHangoutState>(
        CreateHangoutViewModel.new);
