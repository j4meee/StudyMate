import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/main.dart';

void main() {
  testWidgets('StudyMate displays app title', (tester) async {
    await tester.pumpWidget(const StudyMateApp());

    expect(find.text('StudyMate'), findsOneWidget);
  });
}