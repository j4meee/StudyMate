import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study_mate/main.dart';
import 'package:study_mate/state/study_mate_state.dart';
import 'package:study_mate/ui/assignments/assignment_list_screen.dart';
import 'package:study_mate/ui/dashboard/dashboard_screen.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('StudyMate displays app title', (tester) async {
    await tester.pumpWidget(const StudyMateApp());
    await tester.pumpAndSettle();

    expect(find.text('StudyMate'), findsOneWidget);
  });

  testWidgets('View all selects the Assignments tab', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const StudyMateApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('View all'));
    await tester.pumpAndSettle();

    expect(find.byType(AssignmentListScreen), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
  });

  testWidgets('empty dashboard offers a way to open assignments', (
    tester,
  ) async {
    final data = StudyMateState();
    var opened = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DashboardScreen(
            data: data,
            onToggle: data.toggleAssignmentStatus,
            onOpen: (_) {},
            onViewAll: () => opened = true,
          ),
        ),
      ),
    );

    expect(find.text('No assignments yet'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    await tester.tap(find.text('Open assignments'));
    expect(opened, isTrue);
  });

  testWidgets('finishing every task keeps progress and View all', (
    tester,
  ) async {
    await tester.pumpWidget(const StudyMateApp());
    await tester.pumpAndSettle();
    final boxes = find.byType(Checkbox);
    final dashboard = tester.widget<DashboardScreen>(
      find.byType(DashboardScreen),
    );
    final count = dashboard.data.progress.pending;
    expect(count, greaterThan(0));
    for (var i = 0; i < count; i++) {
      await tester.tap(boxes.first);
      await tester.pumpAndSettle();
    }

    expect(find.text('100%'), findsOneWidget);
    expect(find.text('All assignments completed'), findsOneWidget);
    expect(find.text('Upcoming'), findsNothing);
    expect(find.text('Overdue'), findsNothing);
    expect(find.text('View all'), findsOneWidget);
  });
}
