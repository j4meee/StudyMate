import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:study_mate/main.dart';
import 'package:study_mate/model/assignment.dart';
import 'package:study_mate/storage/local_storage.dart';
import 'package:study_mate/state/study_mate_state.dart';

final class _TestStorage extends InMemorySharedPreferencesAsync {
  _TestStorage() : super.empty();
  _TestStorage.withData(super.data) : super.withData();

  bool failNextRead = false;
  bool failNextWrite = false;
  Completer<void>? delayWrite;

  @override
  Future<String?> getString(
    String key,
    SharedPreferencesOptions options,
  ) async {
    if (failNextRead) {
      failNextRead = false;
      throw StateError('Storage read failed');
    }
    return super.getString(key, options);
  }

  @override
  Future<bool> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) async {
    final pending = delayWrite;
    if (pending != null) {
      delayWrite = null;
      await pending.future;
    }
    if (failNextWrite) {
      failNextWrite = false;
      throw StateError('Storage write failed');
    }
    return super.setString(key, value, options);
  }
}

Future<void> _tap(WidgetTester tester, String label) async {
  final target = find.text(label).last;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _startApp(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const StudyMateApp());
  await tester.pumpAndSettle();
}

void main() {
  late _TestStorage storage;

  setUp(() {
    storage = _TestStorage();
    SharedPreferencesAsyncPlatform.instance = storage;
  });

  test('queued writes after a failed save are preserved in order', () async {
    final localStorage = LocalStorage();
    final state = StudyMateState(storage: localStorage);

    storage.failNextWrite = true;
    final first = state.addSubject('Physics');
    final second = state.addSubject('Chemistry');

    await expectLater(first, throwsA(isA<StorageException>()));
    await second;

    expect(state.subjects.map((s) => s.name), ['Chemistry']);

    final reloaded = await localStorage.load();
    expect(reloaded, isNotNull);
    expect(reloaded!.subjects.map((s) => s.name), ['Chemistry']);
  });

  test(
    'legacy studymate_data key loads cleanly and migrates to v1 on save',
    () async {
      final legacyJson = jsonEncode({
        'id': 'ST01',
        'name': 'Student One',
        'subjects': [
          {'id': 'S1', 'studentId': 'ST01', 'name': 'Algorithms'},
        ],
        'assignments': [
          {
            'id': 'A1',
            'subjectId': 'S1',
            'title': 'Graph traversal lab',
            'dueDate': '2026-12-30',
            'priority': Priority.high.name,
            'status': 'pending',
          },
        ],
      });

      storage = _TestStorage.withData({
        LocalStorage.legacyStorageKey: legacyJson,
      });
      SharedPreferencesAsyncPlatform.instance = storage;

      final localStorage = LocalStorage();
      final loaded = await localStorage.load();
      expect(loaded, isNotNull);
      expect(loaded!.subjects.map((s) => s.name), ['Algorithms']);
      expect(loaded.assignments.map((a) => a.title), ['Graph traversal lab']);

      await localStorage.save(loaded);
      final prefs = SharedPreferencesAsync();
      expect(await prefs.getString(LocalStorage.storageKey), isNotNull);
    },
  );

  testWidgets('corrupted JSON shows Retry and never deletes stored data', (
    tester,
  ) async {
    storage = _TestStorage.withData({
      LocalStorage.storageKey: '{not valid json',
    });
    SharedPreferencesAsyncPlatform.instance = storage;

    await _startApp(tester);
    expect(find.text('Retry'), findsOneWidget);
    expect(
      find.text('Your saved data could not be read. Nothing was deleted.'),
      findsOneWidget,
    );

    final prefs = SharedPreferencesAsync();
    expect(await prefs.getString(LocalStorage.storageKey), '{not valid json');

    // Once storage is repaired, tapping Retry loads cleanly.
    await prefs.remove(LocalStorage.storageKey);
    await _tap(tester, 'Retry');
    expect(find.text('StudyMate'), findsOneWidget);
  });

  testWidgets('transient read failure recovers when tapping Retry', (
    tester,
  ) async {
    storage.failNextRead = true;

    await _startApp(tester);
    expect(find.text('Could not load your saved data.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await _tap(tester, 'Retry');
    expect(find.text('StudyMate'), findsOneWidget);
  });

  testWidgets(
    'failed assignment creation keeps draft on screen and retries without duplicates',
    (tester) async {
      await _startApp(tester);
      await _tap(tester, 'Assignments');
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Write defense slides');
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await _tap(tester, 'Mobile Development');
      await _tap(tester, 'Select date');
      await _tap(tester, 'OK');

      storage.failNextWrite = true;
      final submit = find.widgetWithText(FilledButton, 'Add assignment');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();

      // Form stays open with draft intact and shows storage error.
      expect(find.text('Write defense slides'), findsOneWidget);
      expect(
        find.text('Could not save changes. Please try again.'),
        findsOneWidget,
      );

      // Nothing was saved yet on failure.
      final afterFailure = await LocalStorage().load();
      expect(
        afterFailure!.assignments.where(
          (a) => a.title == 'Write defense slides',
        ),
        isEmpty,
      );

      // Retrying Save succeeds once without duplicating.
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();

      expect(find.text('Write defense slides'), findsOneWidget);
      final afterRetry = await LocalStorage().load();
      expect(
        afterRetry!.assignments.where((a) => a.title == 'Write defense slides'),
        hasLength(1),
      );
    },
  );

  testWidgets(
    'failed assignment edit keeps draft and preserves original until retry succeeds',
    (tester) async {
      await _startApp(tester);
      await _tap(tester, 'Normalize the library schema');
      await _tap(tester, 'Edit assignment');

      await tester.enterText(find.byType(TextField), 'Schema v2');
      storage.failNextWrite = true;
      await _tap(tester, 'Save changes');

      expect(find.text('Schema v2'), findsOneWidget);
      expect(
        find.text('Could not save changes. Please try again.'),
        findsOneWidget,
      );

      final beforeRetry = await LocalStorage().load();
      expect(
        beforeRetry!.assignments.any(
          (a) => a.title == 'Normalize the library schema',
        ),
        isTrue,
      );
      expect(
        beforeRetry.assignments.any((a) => a.title == 'Schema v2'),
        isFalse,
      );

      await _tap(tester, 'Save changes');
      expect(find.text('Schema v2'), findsOneWidget);

      final afterRetry = await LocalStorage().load();
      expect(
        afterRetry!.assignments.any((a) => a.title == 'Schema v2'),
        isTrue,
      );
    },
  );

  testWidgets(
    'pressing Back waits during save on forms and does not hide failed detail toggle',
    (tester) async {
      await _startApp(tester);

      // 1) Assignment detail status toggle blocks Back while saving and shows error on failure.
      await _tap(tester, 'Normalize the library schema');
      final detailWrite = Completer<void>();
      storage.delayWrite = detailWrite;
      storage.failNextWrite = true;

      await tester.tap(find.text('Mark as completed'));
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pump();
      // Still on detail screen because PopScope blocked Back during save.
      expect(find.text('Assignment details'), findsOneWidget);

      detailWrite.complete();
      await tester.pumpAndSettle();
      // Failure stays visible on detail screen and task remains pending.
      expect(find.text('Assignment details'), findsOneWidget);
      expect(find.text('Mark as completed'), findsOneWidget);
      expect(
        find.text('Could not save changes. Please try again.'),
        findsOneWidget,
      );

      // Now Back works once saving finished.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('StudyMate'), findsOneWidget);

      // 2) Subject form blocks Back while saving.
      await _tap(tester, 'Subjects');
      await tester.tap(find.byTooltip('Add subject'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Operating Systems');

      final subjectWrite = Completer<void>();
      storage.delayWrite = subjectWrite;

      await tester.tap(find.widgetWithText(FilledButton, 'Add subject'));
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text('Subject name'), findsOneWidget);

      subjectWrite.complete();
      await tester.pumpAndSettle();
      expect(find.text('Operating Systems'), findsOneWidget);
    },
  );
}
