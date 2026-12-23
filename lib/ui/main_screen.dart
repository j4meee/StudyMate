import 'package:material_ui/material_ui.dart';

import 'widgets/app_bottom_navigation.dart';
import 'dashboard/dashboard_screen.dart';
import 'assignments/assignment_list_screen.dart';
import '../state/study_mate_state.dart';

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

  @override
  void initState() {
    super.initState();
    data.loadSampleData();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      DashboardScreen(
        data: data,
        onToggle: (task) {
          setState(() {
            data.toggleAssignmentStatus(task);
          });
        },
      ),
      const AssignmentListScreen(),
      const Center(child: Text('Subject List Screen')),
    ];
    return Scaffold(
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            selectedIndex = index;
          });
        },
      ),
      appBar: AppBar(title: const Text('StudyMate')),
      body: screens[selectedIndex],
    );
  }
}
