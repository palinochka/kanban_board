import 'package:flutter/material.dart';
import 'package:kanban_board/view/scroll_behaviour.dart';
import 'view/kanban_board.dart';

void main() {
  runApp(const KpiDriveApp());
}

class KpiDriveApp extends StatelessWidget {
  const KpiDriveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scrollBehavior: NoGlowScrollBehavior(),
      title: 'KPI-DRIVE Канбан',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const KanbanBoardView(),
    );
  }
}
