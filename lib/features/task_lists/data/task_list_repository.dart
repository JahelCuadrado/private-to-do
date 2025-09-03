import '../domain/task_list.dart';

abstract class TaskListRepository {
  Future<List<TaskList>> fetchTaskLists();
  Future<void> addTaskList(TaskList list);
  Future<void> removeTaskList(String id);
  Future<void> updateTaskList(TaskList list);
}

class InMemoryTaskListRepository implements TaskListRepository {
  final List<TaskList> _lists = [];

  @override
  Future<List<TaskList>> fetchTaskLists() async => List<TaskList>.from(_lists);

  @override
  Future<void> addTaskList(TaskList list) async {
    _lists.add(list);
  }

  @override
  Future<void> removeTaskList(String id) async {
    _lists.removeWhere((l) => l.id == id);
  }

  @override
  Future<void> updateTaskList(TaskList list) async {
    final idx = _lists.indexWhere((l) => l.id == list.id);
    if (idx != -1) _lists[idx] = list;
  }
}
