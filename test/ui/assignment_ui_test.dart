import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:study_mate/main.dart';
import 'package:study_mate/storage/local_storage.dart';
import 'package:study_mate/state/study_mate_state.dart';
import 'package:study_mate/ui/assignments/assignment_list_screen.dart';
import 'package:study_mate/ui/widgets/assignment_tile.dart';

Future<void> tap(WidgetTester tester, String label) async {
  final target = find.text(label).last;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> start(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const StudyMateApp());
  await tester.pumpAndSettle();
}

Future<void> restart(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(const StudyMateApp());
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  testWidgets('filters separate pending deadlines and completed work', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, 'Assignments');
    for (final heading in ['Overdue', 'Due today', 'Later']) {
      expect(find.text(heading), findsOneWidget);
    }
    expect(find.text('Write SQL join queries'), findsNothing);
    await tap(tester, 'Completed');
    expect(find.text('Write SQL join queries'), findsOneWidget);
    expect(find.text('Due today'), findsNothing);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('No completed assignments'), findsOneWidget);
    await tap(tester, 'Dashboard');
    await restart(tester);
    expect(find.text('0%'), findsOneWidget);
    await tap(tester, 'View all');
    expect(
      DefaultTabController.of(tester.element(find.byType(TabBar))).index,
      2,
    );
    expect(find.byType(AssignmentTile), findsNWidgets(5));
  });

  testWidgets('details toggle, edit, cancel deletion and confirm deletion', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, 'Normalize the library schema');
    expect(find.text('Database Systems'), findsOneWidget);
    expect(find.text('High'), findsOneWidget);
    await tap(tester, 'Mark as completed');
    await tap(tester, 'Edit assignment');
    await tester.enterText(find.byType(TextField), 'Revised schema');
    await tap(tester, 'Save changes');
    expect(find.text('Revised schema'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('40%'), findsOneWidget);
    await restart(tester);
    expect(find.text('40%'), findsOneWidget);
    await tap(tester, 'Assignments');
    await tap(tester, 'Completed');
    await tap(tester, 'Revised schema');
    await tap(tester, 'Delete assignment');
    await tap(tester, 'Cancel');
    expect(find.text('Revised schema'), findsOneWidget);
    await tap(tester, 'Delete assignment');
    await tap(tester, 'Delete');
    expect(find.text('Revised schema'), findsNothing);
    expect(find.text('Write SQL join queries'), findsOneWidget);
    await tap(tester, 'Dashboard');
    await restart(tester);
    expect(find.text('25%'), findsOneWidget);
  });

  testWidgets('add form validates and saves a new task due today', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, 'Assignments');
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    final submit = find.widgetWithText(FilledButton, 'Add assignment');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Enter an assignment title.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Prepare slides');
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tap(tester, 'Mobile Development');
    await tap(tester, 'Select date');
    await tap(tester, 'OK');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Prepare slides'), findsOneWidget);
    await restart(tester);
    expect(find.text('1 of 6 assignments completed'), findsOneWidget);
  });

  testWidgets('saved empty student stays empty and subject changes persist', (
    tester,
  ) async {
    await LocalStorage().save(StudyMateState().student);
    await start(tester);
    expect(find.text('No assignments yet'), findsOneWidget);
    await tap(tester, 'Subjects');
    expect(find.text('No subjects yet'), findsOneWidget);
    await tester.tap(find.byTooltip('Add subject'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Economics');
    await tester.tap(find.widgetWithText(FilledButton, 'Add subject'));
    await tester.pumpAndSettle();
    await tap(tester, 'Economics');
    await tap(tester, 'Rename subject');
    await tester.enterText(find.byType(TextField), 'Econometrics');
    await tap(tester, 'Save changes');
    await restart(tester);
    await tap(tester, 'Subjects');
    await tap(tester, 'Econometrics');
    await tap(tester, 'Delete subject');
    await tap(tester, 'Delete');
    await restart(tester);
    await tap(tester, 'Subjects');
    expect(find.text('No subjects yet'), findsOneWidget);
  });

  testWidgets('subjects with assignments cannot be deleted', (tester) async {
    await start(tester);
    await tap(tester, 'Subjects');
    await tap(tester, 'Mobile Development');
    await tap(tester, 'Delete subject');
    await tap(tester, 'Delete');
    expect(find.text('Cannot delete subject'), findsOneWidget);
    await tap(tester, 'OK');
    expect(find.text('Mobile Development'), findsOneWidget);
  });

  testWidgets('invalid stored data is never replaced with sample data', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({
          LocalStorage.storageKey: 'broken',
        });
    await start(tester);
    expect(find.text('Retry'), findsOneWidget);
    final prefs = SharedPreferencesAsync();
    expect(await prefs.getString(LocalStorage.storageKey), 'broken');
  });

  testWidgets('empty list and fully completed list show different messages', (
    tester,
  ) async {
    final data = StudyMateState();
    Widget screen() => MaterialApp(
      home: AssignmentListScreen(
        data: data,
        showAll: false,
        onToggle: data.toggleAssignmentStatus,
        onOpen: (_) {},
      ),
    );
    await tester.pumpWidget(screen());
    expect(find.text('No assignments yet'), findsOneWidget);
    data.loadSampleData();
    for (final task in data.assignments.where((t) => !t.isCompleted)) {
      data.toggleAssignmentStatus(task);
    }
    await tester.pumpWidget(screen());
    expect(find.text('No pending assignments'), findsOneWidget);
  });
}
