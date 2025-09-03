import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/task_list.dart';
import 'task_lists_provider.dart';
import 'task_detail_panel.dart';

class TaskListsPage extends ConsumerWidget {
  const TaskListsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lists = ref.watch(taskListsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Listas de Tareas')),
      body: ListView.builder(
        itemCount: lists.length,
        itemBuilder: (context, index) {
          final list = lists[index];
          return ExpansionTile(
            leading: Text(list.icon, style: const TextStyle(fontSize: 24)),
            title: Text(list.name),
            children: list.tasks
                .asMap()
                .entries
                .map(
                  (entry) => ListTile(
                    title: Text(
                      entry.value.title,
                      style: TextStyle(
                        decoration:
                            entry.value.isCompleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: Text(entry.value.description ?? ''),
                    trailing: Icon(
                        entry.value.isImportant ? Icons.star : Icons.star_border),
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => TaskDetailPanel(
                          listId: list.id,
                          taskIndex: entry.key,
                          onClose: () => Navigator.of(context).pop(),
                        ),
                      );
                    },
                  ),
                )
                .toList(),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Ejemplo de agregar lista
          ref.read(taskListsProvider.notifier).addList(
                TaskList(
                    id: DateTime.now().toString(),
                    name: 'Nueva Lista',
                    icon: '📝',
                    tasks: []),
              );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
