import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/hangout_repository.dart';
import '../models/hangout.dart';

/// Everything the feed screen needs to render.
class FeedState {
  final List<Hangout> hangouts;
  final DateTime now;

  const FeedState({required this.hangouts, required this.now});

  /// Upcoming / ongoing hangouts inside the window, soonest first.
  List<Hangout> get visible =>
      hangouts.where((h) => h.isVisibleAt(now)).toList()
        ..sort((a, b) => a.startTime.compareTo(b.startTime));

  FeedState copyWith({List<Hangout>? hangouts, DateTime? now}) =>
      FeedState(hangouts: hangouts ?? this.hangouts, now: now ?? this.now);
}

/// ViewModel: holds UI state, exposes actions, talks to the repository.
class FeedViewModel extends Notifier<FeedState> {
  HangoutRepository get _repo => ref.read(hangoutRepositoryProvider);

  @override
  FeedState build() {
    // Tick so "starts in X min" and expiry stay fresh.
    final timer = Timer.periodic(
      const Duration(seconds: 20),
      (_) => state = state.copyWith(now: DateTime.now()),
    );
    ref.onDispose(timer.cancel);

    return FeedState(hangouts: _repo.loadAll(), now: DateTime.now());
  }

  void create({
    required String title,
    required String place,
    required DateTime startTime,
    required int maxPeople,
  }) {
    final h = Hangout.create(
      title: title,
      place: place,
      startTime: startTime,
      maxPeople: maxPeople,
    );
    _commit([...state.hangouts, h]);
  }

  /// Returns false if the join was refused (full or already joined).
  bool join(String id) => _update(id, (h) => h.join());

  void leave(String id) => _update(id, (h) => h.leave());

  bool _update(String id, Hangout? Function(Hangout h) change) {
    final i = state.hangouts.indexWhere((h) => h.id == id);
    if (i < 0) return false;
    final updated = change(state.hangouts[i]);
    if (updated == null) return false;
    _commit([...state.hangouts]..[i] = updated);
    return true;
  }

  /// State updates first (instant UI), then persist.
  void _commit(List<Hangout> next) {
    state = state.copyWith(hangouts: next, now: DateTime.now());
    _repo.saveAll(next);
  }
}

final feedViewModelProvider =
    NotifierProvider<FeedViewModel, FeedState>(FeedViewModel.new);
