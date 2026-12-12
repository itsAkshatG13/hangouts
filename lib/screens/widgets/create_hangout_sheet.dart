import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/create_hangout_view_model.dart';

class CreateHangoutSheet extends ConsumerWidget {
  const CreateHangoutSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(createHangoutViewModelProvider);
    final vm = ref.read(createHangoutViewModelProvider.notifier);
    final time = TimeOfDay(hour: form.hour, minute: form.minute);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('New hangout', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: form.title,
              onChanged: vm.setTitle,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Title',
                border: const OutlineInputBorder(),
                errorText: form.titleError,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: form.place,
              onChanged: vm.setPlace,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Place',
                border: const OutlineInputBorder(),
                errorText: form.placeError,
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: time,
                );
                if (picked != null) vm.setTime(picked.hour, picked.minute);
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Start time',
                  border: const OutlineInputBorder(),
                  errorText: form.timeError,
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(time.format(context))),
                    const Icon(Icons.access_time),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: form.maxPeople,
              onChanged: vm.setMaxPeople,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Max people (including you)',
                border: const OutlineInputBorder(),
                errorText: form.maxError,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                if (vm.submit()) Navigator.of(context).pop();
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}
