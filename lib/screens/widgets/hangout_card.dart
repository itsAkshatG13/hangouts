import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/hangout.dart';
import '../../data/feed_view_model.dart';

class HangoutCard extends ConsumerWidget {
  final Hangout hangout;
  final DateTime now;

  const HangoutCard({super.key, required this.hangout, required this.now});

  String _startLabel(BuildContext context) {
    final clock = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(hangout.startTime));
    final diff = hangout.startTime.difference(now);
    if (diff.isNegative) return 'Happening now · started $clock';
    if (diff.inMinutes < 60) return '$clock · in ${diff.inMinutes + 1} min';
    return '$clock · in ${diff.inHours}h ${diff.inMinutes % 60}m';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.read(feedViewModelProvider.notifier);
    final h = hangout;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(h.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.place_outlined, size: 18),
                const SizedBox(width: 6),
                Expanded(child: Text(h.place)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.schedule, size: 18),
                const SizedBox(width: 6),
                Expanded(child: Text(_startLabel(context))),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Chip(
                  avatar: Icon(
                    h.isFull ? Icons.block : Icons.people_outline,
                    size: 18,
                  ),
                  label: Text(
                    h.isFull
                        ? 'Full'
                        : '${h.spotsLeft} ${h.spotsLeft == 1 ? 'spot' : 'spots'} left',
                  ),
                ),
                const Spacer(),
                if (h.hasJoined)
                  OutlinedButton(
                    onPressed: () => vm.leave(h.id),
                    child: const Text('Leave'),
                  )
                else
                  FilledButton(
                    onPressed: h.isFull
                        ? null
                        : () {
                            if (!vm.join(h.id)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Sorry, this hangout is full'),
                                ),
                              );
                            }
                          },
                    child: Text(h.isFull ? 'Full' : 'Join'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
