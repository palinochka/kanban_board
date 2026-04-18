import 'dart:math';
import 'package:flutter/material.dart';
import '../core/notifier.dart';
import '../core/task_model.dart';
import '../services/api_service.dart';

class KanbanViewmodel extends Observable {
  final ApiService _apiService = ApiService();
  List<TaskModel> _tasks = [];
  bool _isLoading = true;
  bool isLoaded = false;
  String? _error;

  bool get isLoading => _isLoading;

  String? get error => _error;

  bool get isTaskEmpty => _tasks.isEmpty;

  void init() async {
    loadTasks();
  }

  Future<void> loadTasks() async {
    _isLoading = true;
    _error = null;
    notify();
    try {
      final tasks = await _apiService.fetchTasks();
      _tasks = tasks;
      _isLoading = false;
      isLoaded = true;
      notify();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notify();
    }
  }

  Map<int, List<TaskModel>> getGroupedTasks() {
    //returns sorted tasks
    final Map<int, List<TaskModel>> grouped = {};
    for (var task in _tasks) {
      grouped.putIfAbsent(task.parentId, () => []);
      grouped[task.parentId]?.add(task);
    }
    for (final key in grouped.keys) {
      final group = grouped[key];
      if (group != null) {
        group.sort((a, b) => a.order.compareTo(b.order));
      }
    }
    return grouped;
  }

  List<int> getFolderIds(Map<int, List<TaskModel>> grouped) {
    final ids = grouped.keys.toList();
    ids.sort();
    return ids;
  }

  Future<void> onTaskReorderWithinColumn(
    BuildContext context,
    int folderId,
    TaskModel task,
    int newIndex,
  ) async {
    _localReorder(folderId, task, newIndex);
    try {
      await _apiService.saveTaskField(
        indicatorToMoId: task.indicatorToMoId,
        fieldName: 'order',
        fieldValue: (newIndex).toString(),
      );
    } catch (e) {
      await loadTasks();
      notify();
      if (context.mounted) {
        _showError(context);
      }
    }
  }

  void _localReorder(int folderId, TaskModel task, int newIndex) {
    // for instant reorder for users
    final oldIndex = task.order;
    final folder = _tasks.where((e) => folderId == e.parentId).toList();
    final isItGoesUp = oldIndex > newIndex;

    if (isItGoesUp) {
      // if task goes up
      for (var task in folder) {
        final taskOrder = task.order;
        if (taskOrder < newIndex) {
          continue;
        } else if (taskOrder > oldIndex) {
          continue;
        } else {
          task.order = taskOrder + 1;
        }
      }
      task.order = newIndex;
    } else {
      // if task goes down
      for (var task in folder) {
        final taskOrder = task.order;

        if (taskOrder < oldIndex) {
          continue;
        } else if (taskOrder > newIndex) {
          continue;
        } else {
          task.order = taskOrder - 1;
        }
      }
      task.order = newIndex;
    }
    notify();
  }

  Future<void> moveTaskToFolder(
    BuildContext context,
    TaskModel task,
    int targetFolderId,
  ) async {
    _localMoveToFolder(task, targetFolderId);
    try {
      await _apiService.saveTaskField(
        indicatorToMoId: task.indicatorToMoId,
        fieldName: 'parent_id',
        fieldValue: targetFolderId.toString(),
      );

      await _apiService.saveTaskField(
        indicatorToMoId: task.indicatorToMoId,
        fieldName: 'order',
        fieldValue: task.order.toString(),
      );
    } catch (e) {
      await loadTasks();
      notify();
      if (context.mounted) {
        _showError(context);
      }
    }
  }

  void _localMoveToFolder(TaskModel task, int targetFolderId) {
    // for instant reorder for users
    task.parentId = targetFolderId;
    final folder = _tasks.where((e) => e.parentId == targetFolderId);
    final maxOrder = folder.map((e) => e.order).reduce(max);
    task.order = maxOrder + 1;
    notify();
  }

  void _showError(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Что-то пошло не так: $e'),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
