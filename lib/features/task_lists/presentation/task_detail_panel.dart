import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/task_list.dart';
import 'task_lists_provider.dart';

class TaskDetailPanel extends ConsumerStatefulWidget {
  final String listId;
  final int taskIndex;
  final VoidCallback? onClose;
  const TaskDetailPanel({super.key, required this.listId, required this.taskIndex, this.onClose});

  @override
  ConsumerState<TaskDetailPanel> createState() => _TaskDetailPanelState();
}

class _TaskDetailPanelState extends ConsumerState<TaskDetailPanel> {
  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Consumer(
          builder: (context, ref, _) {
            final lists = ref.watch(taskListsProvider);
            final list = lists.firstWhere((l) => l.id == widget.listId);
            final task = list.tasks[widget.taskIndex];
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
              ),
              child: SingleChildScrollView(
                controller: scrollController,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(task.title, style: Theme.of(context).textTheme.headlineSmall),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: widget.onClose,
                          ),
                        ],
                      ),
                      if (task.description != null && task.description!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Text(task.description!),
                        ),
                      if (task.dueDate != null)
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 18),
                            const SizedBox(width: 8),
                            Text('Vence: ${task.dueDate}'),
                          ],
                        ),
                      if (task.isImportant)
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 18),
                            const SizedBox(width: 8),
                            const Text('Importante'),
                          ],
                        ),
                      CheckboxListTile(
                        value: task.isCompleted,
                        title: const Text('Completada'),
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
                          final updatedTasks = List<Task>.from(list.tasks);
                          updatedTasks[widget.taskIndex] = updatedTask;
                          final updatedList = TaskList(
                            id: list.id,
                            name: list.name,
                            icon: list.icon,
                            tasks: updatedTasks,
                            groupId: list.groupId,
                          );
                          ref.read(taskListsProvider.notifier).updateList(updatedList);
                        },
                      ),
                      // Subtareas (Pasos)
                      if (task.steps.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 16),
                            const Text('Pasos:', style: TextStyle(fontWeight: FontWeight.bold)),
                            ...task.steps.map((step) => CheckboxListTile(
                                  value: step.isCompleted,
                                  title: Text(step.title),
                                  onChanged: (_) {},
                                )),
                          ],
                        ),
                      // Etiquetas
                      if (task.tags.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Wrap(
                            spacing: 8,
                            children: task.tags.map((tag) => Chip(label: Text(tag))).toList(),
                          ),
                        ),
                      // Adjuntos (simulado)
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.attach_file),
                        label: const Text('Agregar adjunto'),
                        onPressed: () {},
                      ),
                      // Repetición y recordatorio (simulado)
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.alarm),
                        label: const Text('Agregar recordatorio'),
                        onPressed: () {},
                      ),
                      // Botón para editar tarea
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.edit),
                        label: const Text('Editar tarea'),
                        onPressed: () async {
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
                            final updatedTasks = List<Task>.from(list.tasks);
                            updatedTasks[widget.taskIndex] = updatedTask;
                            final updatedList = TaskList(
                              id: list.id,
                              name: list.name,
                              icon: list.icon,
                              tasks: updatedTasks,
                              groupId: list.groupId,
                            );
                            ref.read(taskListsProvider.notifier).updateList(updatedList);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
