import 'package:material_ui/material_ui.dart';

import '../model/assignment.dart';
import '../storage/local_storage.dart';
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
  StudyMateState? _data;
  bool loading = true;
  String? _loadError;

  int selectedIndex = 0;
  bool showAll = false;

  void selectTab(int index) {
    setState(() {
      selectedIndex = index;
      showAll = false;
    });
  }

  void _showSaveError({VoidCallback? onRetry}) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Could not save changes. Please try again.'),
        action: onRetry == null
            ? null
            : SnackBarAction(label: 'Retry', onPressed: onRetry),
      ),
    );
  }

  Future<void> _retryInitialSave(StudyMateState state) async {
    try {
      await state.saveCurrentState();
    } on StorageException {
      _showSaveError(onRetry: () => _retryInitialSave(state));
    }
  }

  Future<void> toggleAssignment(Assignment task) async {
    final data = _data;
    if (data == null) return;
    try {
      await data.toggleAssignmentStatus(task);
      if (mounted) setState(() {});
    } on StorageException {
      _showSaveError();
    }
  }

  Future<void> openDetails(Assignment task) async {
    final data = _data;
    if (data == null) return;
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
      final loadedData = StudyMateState(student: student, storage: storage);
      if (student == null) {
        loadedData.loadSampleData();
        try {
          await loadedData.saveCurrentState();
        } on StorageException {
          _showSaveError(onRetry: () => _retryInitialSave(loadedData));
        }
      }
      if (!mounted) return;
      setState(() {
        _data = loadedData;
        loading = false;
        _loadError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        loading = false;
        _loadError =
            error is FormatException ||
                error is TypeError ||
                error is ArgumentError
            ? 'Your saved data could not be read. Nothing was deleted.'
            : 'Could not load your saved data.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loadError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_loadError!, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _loadError = null;
                      loading = true;
                    });
                    loadStudent();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final data = _data;
    if (loading || data == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final navigation = AppBottomNavigation(
      selectedIndex: selectedIndex,
      onDestinationSelected: selectTab,
    );
    if (selectedIndex == 2) {
      return SubjectListScreen(data: data, bottomNavigationBar: navigation);
    }
    final today = MaterialLocalizations.of(context)
        .formatFullDate(DateTime.now());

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
            if (selectedIndex == 0) ...[
              const Text(
                'StudyMate',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 28,
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                today,
                style: const TextStyle(
                  fontFamily: 'DM Sans',
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                  color: AppTheme.secondaryText,
                ),
              ),
            ] else
              const Text('Assignments'),
          ],
        ),
      ),
      body: screens[selectedIndex],
    );
  }
}
