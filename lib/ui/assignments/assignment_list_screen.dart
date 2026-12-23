import 'package:material_ui/material_ui.dart';

import '../../model/assignment.dart';
import '../../state/study_mate_state.dart';
import '../theme/app_theme.dart';
import '../widgets/assignment_tile.dart';
import '../widgets/empty_placeholder.dart';
import 'assignment_form_screen.dart';

class AssignmentListScreen extends StatefulWidget {
  final StudyMateState data;
  final bool showAll;
  final ValueChanged<Assignment> onToggle;
  final ValueChanged<Assignment> onOpen;

  const AssignmentListScreen({
    super.key,
    required this.data,
    required this.showAll,
    required this.onToggle,
    required this.onOpen,
  });

  @override
  State<AssignmentListScreen> createState() => _AssignmentListScreenState();
}

class _AssignmentListScreenState extends State<AssignmentListScreen> {
  Future<void> addAssignment(TabController tabs) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AssignmentFormScreen(
          student: widget.data.student,
          assignmentService: widget.data.assignmentService,
          onSaved: widget.data.onChanged,
        ),
      ),
    );
    if (!mounted || saved != true) return;
    if (tabs.index == 1) tabs.animateTo(0);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final today = DateTime.now();
    final dueToday = <Assignment>[];
    final later = <Assignment>[];
    for (final task in data.upcomingAssignments) {
      (DateUtils.isSameDay(today, task.dueDate) ? dueToday : later).add(task);
    }
    final pending = {
      'Overdue': data.overdueAssignments
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate)),
      'Due today': dueToday,
      'Later': later,
    };
    final completed =
        data.assignments.where((task) => task.isCompleted).toList()
          ..sort((a, b) => b.dueDate.compareTo(a.dueDate));
    final done = {'Completed': completed};

    return DefaultTabController(
      length: 3,
      initialIndex: widget.showAll ? 2 : 0,
      child: Scaffold(
        body: Column(
          children: [
            const Material(
              color: AppTheme.cardColor,
              child: TabBar(
                labelColor: AppTheme.primaryColor,
                unselectedLabelColor: AppTheme.secondaryText,
                indicatorColor: AppTheme.primaryColor,
                labelPadding: EdgeInsets.symmetric(horizontal: 4),
                tabs: [
                  Tab(text: 'Pending'),
                  Tab(text: 'Completed'),
                  Tab(text: 'All'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  taskList(pending, 'No pending assignments'),
                  taskList(done, 'No completed assignments'),
                  taskList({...pending, ...done}, 'No assignments yet'),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: Builder(
          builder: (context) => FloatingActionButton(
            tooltip: 'Add assignment',
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
            onPressed: () => addAssignment(DefaultTabController.of(context)),
            child: const Icon(Icons.add),
          ),
        ),
      ),
    );
  }

  Widget taskList(Map<String, List<Assignment>> groups, String emptyText) {
    if (widget.data.assignments.isEmpty) {
      return const EmptyPlaceholder(
        title: 'No assignments yet',
        message: 'Tap + to add your first assignment.',
      );
    }
    if (groups.values.every((tasks) => tasks.isEmpty)) {
      return Center(child: Text(emptyText));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
      children: [
        for (final group in groups.entries)
          if (group.value.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                group.key == 'Completed'
                    ? '${group.value.length} completed'
                    : group.key,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: switch (group.key) {
                    'Overdue' => AppTheme.overdueColor,
                    'Completed' => AppTheme.completedColor,
                    _ => AppTheme.primaryColor,
                  },
                ),
              ),
            ),
            for (final task in group.value)
              AssignmentTile(
                task: task,
                status: widget.data.getStatus(task),
                onToggle: () => widget.onToggle(task),
                onOpen: () => widget.onOpen(task),
              ),
          ],
      ],
    );
  }
}
