import 'package:material_ui/material_ui.dart';

import '../model/assignment.dart';
import '../repository/local_storage.dart';
import '../state/study_mate_state.dart';
import 'assignments/assignment_detail_screen.dart';
import 'assignments/assignment_list_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'subjects/subject_list_screen.dart';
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
  final storage = LocalStorage();
  late final StudyMateState data;
  bool loading = true;
  bool loadFailed = false;
  Future<void> pendingSave = Future.value();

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
    loadStudent();
  }

  Future<void> loadStudent() async {
    try {
      final student = await storage.load();
      if (!mounted) return;
      data = StudyMateState(student: student, onChanged: saveStudent);
      if (student == null) {
        data.loadSampleData();
        saveStudent();
      }
      setState(() => loading = false);
    } catch (error) {
      if (mounted) setState(() => loadFailed = true);
    }
  }

  void saveStudent() {
    // Keep rapid checkbox changes in order even when a write is slow.
    pendingSave = pendingSave
        .then((_) => storage.save(data.student))
        .catchError((Object error) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Changes could not be saved on this device.'),
              action: SnackBarAction(label: 'Retry', onPressed: saveStudent),
            ),
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    if (loadFailed) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Could not load your saved data.'),
              TextButton(
                onPressed: () {
                  setState(() => loadFailed = false);
                  loadStudent();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final navigation = AppBottomNavigation(
      selectedIndex: selectedIndex,
      onDestinationSelected: selectTab,
    );
    if (selectedIndex == 2) {
      return SubjectListScreen(
        student: data.student,
        subjectService: data.subjectService,
        onDataChanged: saveStudent,
        bottomNavigationBar: navigation,
      );
    }
    final today = MaterialLocalizations.of(context)
        .formatFullDate(DateTime.now());

    const titles = ['StudyMate', 'Assignments'];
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
    ];
    return Scaffold(
      bottomNavigationBar: navigation,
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
