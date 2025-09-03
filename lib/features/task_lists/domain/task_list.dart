import 'package:equatable/equatable.dart';

class TaskList extends Equatable {
  final String id;
  final String name;
  final String icon;
  final List<Task> tasks;
  final String? groupId;

  const TaskList({
    required this.id,
    required this.name,
    required this.icon,
    required this.tasks,
    this.groupId,
  });

  @override
  List<Object?> get props => [id, name, icon, tasks, groupId];
}

class Task extends Equatable {
  final String id;
  final String title;
  final String? description;
  final DateTime? dueDate;
  final bool isImportant;
  final bool isCompleted;
  final List<Step> steps;
  final List<String> tags;

  const Task({
    required this.id,
    required this.title,
    this.description,
    this.dueDate,
    this.isImportant = false,
    this.isCompleted = false,
    this.steps = const [],
    this.tags = const [],
  });

  @override
  List<Object?> get props => [id, title, description, dueDate, isImportant, isCompleted, steps, tags];
}

class Step extends Equatable {
  final String id;
  final String title;
  final bool isCompleted;

  const Step({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  @override
  List<Object?> get props => [id, title, isCompleted];
}

class ListGroup extends Equatable {
  final String id;
  final String name;

  const ListGroup({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}
