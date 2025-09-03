import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/task_list.dart';
import 'task_lists_provider.dart';
import 'task_detail_panel.dart';

class TaskPage extends ConsumerStatefulWidget {
  final TaskList list;
  const TaskPage({super.key, required this.list});

  @override
  ConsumerState<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends ConsumerState<TaskPage> {
  @override
  Widget build(BuildContext context) {
    final lists = ref.watch(taskListsProvider);
    final currentList = lists.firstWhere((l) => l.id == widget.list.id, orElse: () => widget.list);
    return Scaffold(
      appBar: AppBar(title: Text(currentList.name)),
      body: ListView.builder(
        itemCount: currentList.tasks.length,
        itemBuilder: (context, index) {
          final task = currentList.tasks[index];
          return ListTile(
            leading: Checkbox(
              value: task.isCompleted,
              onChanged: (checked) {
                final updatedTask = Task(
                  id: task.id,
                  title: task.title,
                  description: task.description,
                  dueDate: task.dueDate,
                  isImportant: task.isImportant,
                  isCompleted: checked ?? false,
                  steps: task.steps,
                  tags: task.tags,
                );
                final updatedTasks = List<Task>.from(currentList.tasks);
                updatedTasks[index] = updatedTask;
                final updatedList = TaskList(
                  id: currentList.id,
                  name: currentList.name,
                  icon: currentList.icon,
                  tasks: updatedTasks,
                  groupId: currentList.groupId,
                );
                ref.read(taskListsProvider.notifier).updateList(updatedList);
              },
            ),
            title: Text(
              task.title,
              style: TextStyle(
                decoration: task.isCompleted ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Text(task.description ?? ''),
            trailing: IconButton(
              icon: Icon(task.isImportant ? Icons.star : Icons.star_border),
              onPressed: () {
                final updatedTask = Task(
                  id: task.id,
                  title: task.title,
                  description: task.description,
                  dueDate: task.dueDate,
                  isImportant: !task.isImportant,
                  isCompleted: task.isCompleted,
                  steps: task.steps,
                  tags: task.tags,
                );
                final updatedTasks = List<Task>.from(currentList.tasks);
                updatedTasks[index] = updatedTask;
                final updatedList = TaskList(
                  id: currentList.id,
                  name: currentList.name,
                  icon: currentList.icon,
                  tasks: updatedTasks,
                  groupId: currentList.groupId,
                );
                ref.read(taskListsProvider.notifier).updateList(updatedList);
              },
            ),
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => TaskDetailPanel(
                  listId: currentList.id,
                  taskIndex: index,
                  onClose: () => Navigator.of(context).pop(),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final newTask = Task(
            id: DateTime.now().toString(),
            title: 'Nueva Tarea',
            description: '',
            dueDate: null,
            isImportant: false,
            isCompleted: false,
            steps: [],
            tags: [],
          );
          final updatedList = TaskList(
            id: currentList.id,
            name: currentList.name,
            icon: currentList.icon,
            tasks: [...currentList.tasks, newTask],
            groupId: currentList.groupId,
          );
          ref.read(taskListsProvider.notifier).updateList(updatedList);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
