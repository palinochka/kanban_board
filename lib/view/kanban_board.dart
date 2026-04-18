import 'package:flutter/material.dart';
import '../core/notifier.dart';
import '../core/task_model.dart';
import '../model/kanban_viewmodel.dart';

class KanbanBoardView extends StatefulWidget {
  const KanbanBoardView({super.key});

  @override
  State<KanbanBoardView> createState() => _KanbanBoardViewState();
}

class _KanbanBoardViewState extends State<KanbanBoardView> implements Notifier {
  final KanbanViewmodel model = KanbanViewmodel();

  static const Color _folderColor = Color(0xFF141414);

  @override
  void initState() {
    super.initState();
    model.addNotifier(this);
    model.init();
  }

  @override
  void dispose() {
    model.removeNotifier(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101010),
        title: const Text('KPI-DRIVE Канбан'),
        centerTitle: true,
        actions: [
          if (!model.isLoading)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: model.loadTasks,
              tooltip: 'Обновить',
            ),
        ],
      ),
      body: model.error != null && model.isTaskEmpty
          ? _buildErrorView()
          : _buildKanbanBoard(),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          const Text(
            'Ошибка загрузки данных',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              model.error ?? 'Неизвестная ошибка',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: model.loadTasks,
            icon: const Icon(Icons.refresh),
            label: const Text('Повторить'),
          ),
        ],
      ),
    );
  }

  Widget _buildKanbanBoard() {
    final grouped = model.getGroupedTasks();
    final folderIds = model.getFolderIds(grouped);
    final Widget child;
    if (grouped.isEmpty) {
      child = Center(
        child: Text(
          model.isLoaded ? 'Нет задач' : 'Идет загрузка...',
          style: const TextStyle(fontSize: 18, color: Colors.grey),
        ),
      );
    } else {
      child = SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const AlwaysScrollableScrollPhysics(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: folderIds.map((folderId) {
            return _columnView(folderId, grouped[folderId] ?? []);
          }).toList(),
        ),
      );
    }
    if (model.isLoading) {
      return Stack(
        children: [
          Opacity(opacity: 0.7, child: child),
          const Center(child: CircularProgressIndicator()),
        ],
      );
    }
    return child;
  }

  Widget _columnView(int folderId, List<TaskModel> tasks) {
    return DragTarget<TaskModel>(
      onWillAcceptWithDetails: (data) {
        return data.data.parentId != folderId;
      },
      onAcceptWithDetails: (data) {
        model.moveTaskToFolder(context, data.data, folderId);
      },
      builder: (context, candidateData, rejectedData) {
        final isOnTarget = candidateData.isNotEmpty;
        return Container(
          width: 280,
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isOnTarget ? _folderColor : const Color(0xFF1c1a20),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _folderColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(8),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Папка $folderId',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${tasks.length} задач',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: tasks.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            candidateData.isNotEmpty
                                ? 'Отпустите задачу'
                                : 'Перетащите задачу сюда',
                            style: TextStyle(
                              color: candidateData.isNotEmpty
                                  ? _folderColor
                                  : Colors.grey,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ReorderableListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: tasks.length,
                        onReorder: (oldIndex, newIndex) {
                          if (newIndex > oldIndex) {
                            newIndex--;
                          }
                          model.onTaskReorderWithinColumn(
                            context,
                            folderId,
                            tasks[oldIndex],
                            tasks[newIndex].order,
                          );
                        },
                        itemBuilder: (context, index) {
                          final task = tasks[index];
                          return _TaskCard(
                            key: ValueKey(task.indicatorToMoId),
                            task: task,
                            folderColor: _folderColor,
                          );
                        },
                        proxyDecorator:
                            (
                              Widget child,
                              int index,
                              Animation<double> animation,
                            ) {
                              return Material(
                                elevation: 6.0,
                                borderRadius: BorderRadius.circular(8),
                                child: child,
                              );
                            },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void onChange() => setState(() {});
}

class _TaskCard extends StatelessWidget {
  final TaskModel task;
  final Color folderColor;

  const _TaskCard({super.key, required this.task, required this.folderColor});

  @override
  Widget build(BuildContext context) {
    return Draggable<TaskModel>(
      data: task,
      feedback: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 260,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: _cardView(context)),
      child: _cardView(context),
    );
  }

  Widget _cardView(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: const Color(0xFF242328),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white70,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    task.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
