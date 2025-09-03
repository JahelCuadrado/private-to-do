import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/task_list.dart';

final tasksProvider = StateNotifierProvider<TasksNotifier, List<Task>>((ref) {
  return TasksNotifier();
});

class TasksNotifier extends StateNotifier<List<Task>> {
  TasksNotifier() : super([]);

  void addTask(Task task) {
    state = [...state, task];
  }

  void removeTask(String id) {
    state = state.where((t) => t.id != id).toList();
  }

  void updateTask(Task updated) {
    state = state.map((t) => t.id == updated.id ? updated : t).toList();
  }
}
