import 'package:material_ui/material_ui.dart';

import 'screens/dinner_screen.dart';
import 'theme/app_theme.dart';

class DinnerIdeaApp extends StatelessWidget {
  const DinnerIdeaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dinner Idea Wheel',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const DinnerScreen(),
    );
  }
}
