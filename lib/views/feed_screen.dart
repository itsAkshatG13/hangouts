import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../viewmodels/create_hangout_view_model.dart';
import '../viewmodels/feed_view_model.dart';
import 'create_hangout_sheet.dart';
import 'hangout_card.dart';

/// View: renders state, forwards user actions. No business logic.
class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(feedViewModelProvider);
    final hangouts = feed.visible;

    return Scaffold(
      appBar: AppBar(title: const Text('Hangouts nearby')),
      body: hangouts.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Nothing happening in the next few hours.\nCreate one!',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
              itemCount: hangouts.length,
              itemBuilder: (_, i) =>
                  HangoutCard(hangout: hangouts[i], now: feed.now),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ref.invalidate(createHangoutViewModelProvider); // fresh form
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            builder: (_) => const CreateHangoutSheet(),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('New hangout'),
      ),
    );
  }
}
