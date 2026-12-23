import 'package:material_ui/material_ui.dart';

import '../model/assignment.dart';
import '../state/study_mate_state.dart';
import 'assignments/assignment_detail_screen.dart';
import 'assignments/assignment_list_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/app_bottom_navigation.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() {
    return _MainScreenState();
  }
}

class _MainScreenState extends State<MainScreen> {
  final StudyMateState data = StudyMateState();

  int selectedIndex = 0;
  bool showAll = false;

  void selectTab(int index) {
    setState(() {
      selectedIndex = index;
      showAll = false;
    });
  }

  void toggleAssignment(Assignment task) {
    setState(() => data.toggleAssignmentStatus(task));
  }

  Future<void> openDetails(Assignment task) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AssignmentDetailScreen(data: data, task: task),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    data.loadSampleData();
  }

  @override
  Widget build(BuildContext context) {
    final today = MaterialLocalizations.of(context)
        .formatFullDate(DateTime.now());

    const titles = ['StudyMate', 'Assignments', 'Subjects'];
    final List<Widget> screens = [
      DashboardScreen(
        data: data,
        onViewAll: () {
          setState(() {
            selectedIndex = 1;
            showAll = true;
          });
        },
        onToggle: toggleAssignment,
        onOpen: openDetails,
      ),
      AssignmentListScreen(
        data: data,
        showAll: showAll,
        onToggle: toggleAssignment,
        onOpen: openDetails,
      ),
      const Center(child: Text('Subject List Screen')),
    ];
    return Scaffold(
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: selectedIndex,
        onDestinationSelected: selectTab,
      ),
      appBar: AppBar(
        toolbarHeight: selectedIndex == 0 ? 80 : 56,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titles[selectedIndex],
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
            ),
            if (selectedIndex == 0) ...[
              const SizedBox(height: 4),
              Text(
                today,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.secondaryText,
                ),
              ),
            ],
          ],
        ),
      ),
      body: screens[selectedIndex],
    );
  }
}
