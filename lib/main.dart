import 'package:material_ui/material_ui.dart';

import 'ui/theme/app_theme.dart';

void main() {
  runApp(const StudyMateApp());
}

class StudyMateApp extends StatelessWidget {
  const StudyMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyMate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('StudyMate'),
        ),
        body: const Center(
          child: Text('Hello StudyMate'),
        ),
      ),
    );
  }
}