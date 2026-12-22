import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/app_config.dart';
import 'habit_provider.dart';

/// The smallest example: a list, a text field and one provider. It needs no
/// accounts or keys.
class HabitTrackerLite extends ConsumerStatefulWidget {
  const HabitTrackerLite({super.key});

  @override
  ConsumerState<HabitTrackerLite> createState() => _HabitTrackerLiteState();
}

class _HabitTrackerLiteState extends ConsumerState<HabitTrackerLite> {
  final _title = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _add() {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    ref.read(habitProvider.notifier).add(title);
    _title.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Habits')),
      body: ListView(
        padding: const EdgeInsets.all(AppConfig.spacingM),
        children: [
          TextField(
            controller: _title,
            decoration: InputDecoration(
              hintText: 'New habit',
              suffixIcon: IconButton(
                onPressed: _add,
                tooltip: 'Add',
                icon: const Icon(Icons.add),
              ),
            ),
            onSubmitted: (_) => _add(),
          ),
          const SizedBox(height: AppConfig.spacingM),
          for (final habit in ref.watch(habitProvider))
            CheckboxListTile(
              title: Text(habit.title),
              value: habit.isDone,
              onChanged: (_) => ref.read(habitProvider.notifier).toggle(habit),
            ),
        ],
      ),
    );
  }
}
