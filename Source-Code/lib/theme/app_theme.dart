import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const seed = Color(0xFFB45232);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          surface: const Color(0xFFFFFAF4),
        ),
        scaffoldBackgroundColor: const Color(0xFFFFFAF4),
        cardTheme: const CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
      );
}
