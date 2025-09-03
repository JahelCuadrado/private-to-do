import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/task_list.dart';
import '../data/task_list_repository.dart';

final taskListsProvider = StateNotifierProvider<TaskListsNotifier, List<TaskList>>((ref) {
  return TaskListsNotifier(InMemoryTaskListRepository());
});

final listGroupsProvider = StateNotifierProvider<ListGroupsNotifier, List<ListGroup>>((ref) {
  return ListGroupsNotifier();
});

class TaskListsNotifier extends StateNotifier<List<TaskList>> {
  final TaskListRepository repository;

  TaskListsNotifier(this.repository) : super([]) {
    _loadLists();
  }

  Future<void> _loadLists() async {
    state = await repository.fetchTaskLists();
  }

  Future<void> addList(TaskList list) async {
    await repository.addTaskList(list);
    state = List.from(await repository.fetchTaskLists());
  }

  Future<void> removeList(String id) async {
    await repository.removeTaskList(id);
    state = await repository.fetchTaskLists();
  }

  Future<void> updateList(TaskList list) async {
    await repository.updateTaskList(list);
    state = await repository.fetchTaskLists();
  }
}

class ListGroupsNotifier extends StateNotifier<List<ListGroup>> {
  ListGroupsNotifier() : super([]);

  void addGroup(ListGroup group) {
    state = [...state, group];
  }

  void removeGroup(String id) {
    state = state.where((g) => g.id != id).toList();
  }

  void updateGroup(ListGroup updated) {
    state = state.map((g) => g.id == updated.id ? updated : g).toList();
  }
}
