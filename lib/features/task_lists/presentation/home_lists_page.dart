import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'task_lists_provider.dart';
import '../domain/task_list.dart';
import 'tasks_of_list_page.dart';

class HomeListsPage extends ConsumerWidget {
  const HomeListsPage({super.key});

  void _navigateToTasks(BuildContext context, TaskList list) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TasksOfListPage(list: list)),
    );
  }

  void _showCreateListDialog(BuildContext context, WidgetRef ref, {String? groupId}) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        String selectedEmoji = '📝';
        return Consumer(
          builder: (context, ref, _) {
            return StatefulBuilder(
              builder: (context, setState) => AlertDialog(
                title: const Text('Crear nueva lista'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(hintText: 'Nombre de la lista'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text('Emoji: ', style: const TextStyle(fontWeight: FontWeight.bold)),
                        GestureDetector(
                          onTap: () async {
                            final emoji = await showModalBottomSheet<String>(
                              context: context,
                              builder: (context) => SizedBox(
                                height: 300,
                                child: EmojiPicker(
                                  onEmojiSelected: (category, emoji) {
                                    Navigator.of(context).pop(emoji.emoji);
                                  },
                                ),
                              ),
                            );
                            if (emoji != null) {
                              setState(() {
                                selectedEmoji = emoji;
                              });
                            }
                          },
                          child: Text(selectedEmoji, style: const TextStyle(fontSize: 28)),
                        ),
                      ],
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
                      if (nameController.text.isNotEmpty) {
                        ref.read(taskListsProvider.notifier).addList(
                          TaskList(id: DateTime.now().toString(), name: nameController.text, icon: selectedEmoji, tasks: [], groupId: groupId),
                        );
                        Navigator.of(context).pop();
                      }
                    },
                    child: const Text('Crear'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showCreateGroupDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        String selectedEmoji = '📁';
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: const Text('Crear nuevo grupo'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(hintText: 'Nombre del grupo'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text('Emoji: ', style: const TextStyle(fontWeight: FontWeight.bold)),
                    GestureDetector(
                      onTap: () async {
                        final emoji = await showModalBottomSheet<String>(
                          context: context,
                          builder: (context) => SizedBox(
                            height: 300,
                            child: EmojiPicker(
                              onEmojiSelected: (category, emoji) {
                                Navigator.of(context).pop(emoji.emoji);
                              },
                            ),
                          ),
                        );
                        if (emoji != null) {
                          setState(() {
                            selectedEmoji = emoji;
                          });
                        }
                      },
                      child: Text(selectedEmoji, style: const TextStyle(fontSize: 28)),
                    ),
                  ],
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
                  if (nameController.text.isNotEmpty) {
                    ref.read(listGroupsProvider.notifier).addGroup(
                      ListGroup(id: DateTime.now().toString(), name: nameController.text + ' ' + selectedEmoji),
                    );
                    Navigator.of(context).pop();
                  }
                },
                child: const Text('Crear'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lists = ref.watch(taskListsProvider);
    final groups = ref.watch(listGroupsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Priv To Do')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...groups.map((group) => ExpansionTile(
                title: Text(group.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                children: [
                  ...lists.where((l) => l.groupId == group.id).map((list) => Card(
                    child: ListTile(
                      leading: Text(list.icon, style: const TextStyle(fontSize: 24)),
                      title: Text(list.name),
                      onTap: () => _navigateToTasks(context, list),
                    ),
                  )),
                  ListTile(
                    leading: const Icon(Icons.add),
                    title: const Text('Agregar lista al grupo'),
                    onTap: () => _showCreateListDialog(context, ref, groupId: group.id),
                  ),
                ],
              )),
          const SizedBox(height: 24),
          ...lists.where((l) => l.groupId == null).map((list) => Card(
                child: ListTile(
                  leading: Text(list.icon, style: const TextStyle(fontSize: 24)),
                  title: Text(list.name),
                  onTap: () => _navigateToTasks(context, list),
                ),
              )),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'addList',
            icon: const Icon(Icons.add),
            label: const Text('Crear lista'),
            onPressed: () => _showCreateListDialog(context, ref),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'addGroup',
            icon: const Icon(Icons.group_add),
            label: const Text('Crear grupo'),
            onPressed: () => _showCreateGroupDialog(context, ref),
          ),
        ],
      ),
    );
  }
}
