import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dinner_idea_wheel/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('adds favourites and saves a suggested dinner to the plan', (
    tester,
  ) async {
    await tester.pumpWidget(const DinnerIdeaApp());
    await tester.pumpAndSettle();

    expect(find.text('Dinner Idea Wheel'), findsOneWidget);
    expect(
      find.text('No favourites yet. Add the meals you love to get started.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Add a dish'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Veggie tacos');
    await tester.tap(find.text('Add dish'));
    await tester.pumpAndSettle();

    expect(find.text('Veggie tacos'), findsOneWidget);
    await tester.tap(find.text('Spin the wheel'));
    await tester.pumpAndSettle();
    expect(find.text('Save to meal plan'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(DropdownMenuItem<String>, 'Friday'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save to meal plan'));
    await tester.pumpAndSettle();
    expect(find.text('Veggie tacos'), findsNWidgets(3));
    expect(find.text('Veggie tacos saved for Friday.'), findsOneWidget);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('dinner_idea_wheel.dishes'), '["Veggie tacos"]');
    expect(
      preferences.getString('dinner_idea_wheel.meal_plan'),
      '{"Friday":"Veggie tacos"}',
    );
  });

  testWidgets('rejects duplicate dishes and confirms meal replacement', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'dinner_idea_wheel.dishes': '["Pasta","Soup"]',
      'dinner_idea_wheel.meal_plan': '{"Monday":"Curry"}',
    });
    await tester.pumpWidget(const DinnerIdeaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add a dish'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '  ');
    await tester.tap(find.text('Add dish'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a dish name.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'pasta');
    await tester.tap(find.text('Add dish'));
    await tester.pumpAndSettle();
    expect(
      find.text('That dish is already in your favourites.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Spin the wheel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save to meal plan'));
    await tester.pumpAndSettle();

    expect(find.text('Replace Monday’s dinner?'), findsOneWidget);
    await tester.tap(find.text('Replace meal'));
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('dinner_idea_wheel.dishes'), '["Pasta","Soup"]');
    expect(
      preferences.getString('dinner_idea_wheel.meal_plan'),
      anyOf('{"Monday":"Pasta"}', '{"Monday":"Soup"}'),
    );
  });

  testWidgets('edits dishes and confirms clearing saved data', (tester) async {
    SharedPreferences.setMockInitialValues({
      'dinner_idea_wheel.dishes': '["Pasta"]',
      'dinner_idea_wheel.meal_plan': '{"Wednesday":"Pasta"}',
    });
    await tester.pumpWidget(const DinnerIdeaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit Pasta'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Baked pasta');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Baked pasta'), findsNWidgets(2));

    await tester.ensureVisible(find.byTooltip('Remove meal for Wednesday'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove meal for Wednesday'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Remove Baked pasta'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove Baked pasta'));
    await tester.pumpAndSettle();
    expect(
      find.text('No favourites yet. Add the meals you love to get started.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byTooltip('Clear all saved data'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Clear all saved data'));
    await tester.pumpAndSettle();
    expect(find.text('Clear all saved meals?'), findsOneWidget);
    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('dinner_idea_wheel.dishes'), '[]');
    expect(preferences.getString('dinner_idea_wheel.meal_plan'), '{}');
    expect(
      find.text('No favourites yet. Add the meals you love to get started.'),
      findsOneWidget,
    );
  });
}
