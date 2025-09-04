import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'task_lists_provider.dart';
import '../domain/task_list.dart';
import 'package:audioplayers/audioplayers.dart';

class TasksOfListPage extends ConsumerWidget {
  final TaskList list;
  const TasksOfListPage({super.key, required this.list});

  void _showCreateTaskDialog(BuildContext context, WidgetRef ref) {
    final titleController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final lists = ref.watch(taskListsProvider);
          final currentList = lists.firstWhere((l) => l.id == list.id, orElse: () => list);
          return AlertDialog(
            title: const Text('Crear nueva tarea'),
            content: TextField(
              controller: titleController,
              decoration: const InputDecoration(hintText: 'Título de la tarea'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (titleController.text.isNotEmpty) {
                    final newTask = Task(
                      id: DateTime.now().toString(),
                      title: titleController.text,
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
                    Navigator.of(context).pop();
                  }
                },
                child: const Text('Crear'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(list.name)),
      body: Consumer(
        builder: (context, ref, _) {
          final lists = ref.watch(taskListsProvider);
          final currentList = lists.firstWhere((l) => l.id == list.id, orElse: () => list);
          final completedTasks = currentList.tasks.where((t) => t.isCompleted).toList();
          final incompleteTasks = currentList.tasks.where((t) => !t.isCompleted).toList();
          return ListView(
            children: [
              ...incompleteTasks.map((task) {
                return ListTile(
                  leading: Checkbox(
                    value: task.isCompleted,
                    onChanged: (checked) async {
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
                      final updatedList = TaskList(
                        id: currentList.id,
                        name: currentList.name,
                        icon: currentList.icon,
                        tasks: [
                          ...currentList.tasks.sublist(0, currentList.tasks.indexOf(task)),
                          updatedTask,
                          ...currentList.tasks.sublist(currentList.tasks.indexOf(task) + 1),
                        ],
                        groupId: currentList.groupId,
                      );
                      ref.read(taskListsProvider.notifier).updateList(updatedList);
                      if (checked == true) {
                        try {
                          final player = AudioPlayer();
                          await player.play(AssetSource('/sounds/complete.mp3'));
                        } catch (e) {
                          debugPrint('Error reproduciendo sonido: $e');
                        }
                      }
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
                      List<Task> newTasks = List.from(currentList.tasks);
                      newTasks.removeAt(currentList.tasks.indexOf(task));
                      // Si es completada, mueve al principio de completadas
                      if (updatedTask.isImportant && updatedTask.isCompleted) {
                        // Encuentra el índice del primer completado
                        int firstCompleted = newTasks.indexWhere((t) => t.isCompleted);
                        if (firstCompleted == -1) {
                          newTasks.add(updatedTask);
                        } else {
                          // Inserta justo antes del primer completado
                          newTasks.insert(firstCompleted, updatedTask);
                        }
                      } else if (updatedTask.isImportant && !updatedTask.isCompleted) {
                        newTasks.insert(0, updatedTask);
                      } else {
                        newTasks.insert(currentList.tasks.indexOf(task), updatedTask);
                      }
                      final updatedList = TaskList(
                        id: currentList.id,
                        name: currentList.name,
                        icon: currentList.icon,
                        tasks: newTasks,
                        groupId: currentList.groupId,
                      );
                      ref.read(taskListsProvider.notifier).updateList(updatedList);
                    },
                  ),
                  onTap: () async {
                    final titleController = TextEditingController(text: task.title);
                    final descController = TextEditingController(text: task.description ?? '');
                    final result = await showDialog<Map<String, String>>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Editar tarea'),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextField(
                              controller: titleController,
                              decoration: const InputDecoration(labelText: 'Título'),
                            ),
                            TextField(
                              controller: descController,
                              decoration: const InputDecoration(labelText: 'Descripción'),
                            ),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Cancelar'),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pop({
                                'title': titleController.text,
                                'description': descController.text,
                              });
                            },
                            child: const Text('Guardar'),
                          ),
                        ],
                      ),
                    );
                    if (result != null) {
                      final updatedTask = Task(
                        id: task.id,
                        title: result['title'] ?? task.title,
                        description: result['description'],
                        dueDate: task.dueDate,
                        isImportant: task.isImportant,
                        isCompleted: task.isCompleted,
                        steps: task.steps,
                        tags: task.tags,
                      );
                      final updatedList = TaskList(
                        id: currentList.id,
                        name: currentList.name,
                        icon: currentList.icon,
                        tasks: [
                          ...currentList.tasks.sublist(0, currentList.tasks.indexOf(task)),
                          updatedTask,
                          ...currentList.tasks.sublist(currentList.tasks.indexOf(task) + 1),
                        ],
                        groupId: currentList.groupId,
                      );
                      ref.read(taskListsProvider.notifier).updateList(updatedList);
                    }
                  },
                );
              }),
              if (completedTasks.isNotEmpty)
                ExpansionTile(
                  title: const Text('Completadas'),
                  initiallyExpanded: true,
                  children: completedTasks.map((task) {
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
                          final updatedList = TaskList(
                            id: currentList.id,
                            name: currentList.name,
                            icon: currentList.icon,
                            tasks: [
                              ...currentList.tasks.sublist(0, currentList.tasks.indexOf(task)),
                              updatedTask,
                              ...currentList.tasks.sublist(currentList.tasks.indexOf(task) + 1),
                            ],
                            groupId: currentList.groupId,
                          );
                          ref.read(taskListsProvider.notifier).updateList(updatedList);
                        },
                      ),
                      title: Text(
                        task.title,
                        style: const TextStyle(decoration: TextDecoration.lineThrough),
                      ),
                      subtitle: Text(task.description ?? ''),
                      trailing: Icon(task.isImportant ? Icons.star : Icons.star_border),
                      onTap: () async {
                        final titleController = TextEditingController(text: task.title);
                        final descController = TextEditingController(text: task.description ?? '');
                        final result = await showDialog<Map<String, String>>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Editar tarea'),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextField(
                                  controller: titleController,
                                  decoration: const InputDecoration(labelText: 'Título'),
                                ),
                                TextField(
                                  controller: descController,
                                  decoration: const InputDecoration(labelText: 'Descripción'),
                                ),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Cancelar'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).pop({
                                    'title': titleController.text,
                                    'description': descController.text,
                                  });
                                },
                                child: const Text('Guardar'),
                              ),
                            ],
                          ),
                        );
                        if (result != null) {
                          final updatedTask = Task(
                            id: task.id,
                            title: result['title'] ?? task.title,
                            description: result['description'],
                            dueDate: task.dueDate,
                            isImportant: task.isImportant,
                            isCompleted: task.isCompleted,
                            steps: task.steps,
                            tags: task.tags,
                          );
                          final updatedList = TaskList(
                            id: currentList.id,
                            name: currentList.name,
                            icon: currentList.icon,
                            tasks: [
                              ...currentList.tasks.sublist(0, currentList.tasks.indexOf(task)),
                              updatedTask,
                              ...currentList.tasks.sublist(currentList.tasks.indexOf(task) + 1),
                            ],
                            groupId: currentList.groupId,
                          );
                          ref.read(taskListsProvider.notifier).updateList(updatedList);
                        }
                      },
                    );
                  }).toList(),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateTaskDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}
