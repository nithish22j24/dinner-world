import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _daysOfWeek = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

class DinnerScreen extends StatefulWidget {
  const DinnerScreen({super.key});

  @override
  State<DinnerScreen> createState() => _DinnerScreenState();
}

class _DinnerScreenState extends State<DinnerScreen> {
  static const _dishesKey = 'dinner_idea_wheel.dishes';
  static const _mealPlanKey = 'dinner_idea_wheel.meal_plan';

  final _random = Random();
  List<String> _dishes = [];
  Map<String, String> _mealPlan = {};
  String? _suggestion;
  String _selectedDay = _daysOfWeek.first;
  String? _loadError;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });

    try {
      final preferences = await SharedPreferences.getInstance();
      final savedDishes = preferences.getString(_dishesKey);
      final savedPlan = preferences.getString(_mealPlanKey);
      final decodedDishes =
          savedDishes == null ? <dynamic>[] : jsonDecode(savedDishes);
      if (decodedDishes is! List<dynamic> ||
          decodedDishes.any((dish) => dish is! String)) {
        throw const FormatException('Saved favourite dishes are invalid.');
      }
      final decodedPlan =
          savedPlan == null ? <String, dynamic>{} : jsonDecode(savedPlan);
      if (decodedPlan is! Map<String, dynamic> ||
          decodedPlan.entries.any(
            (entry) =>
                entry.value is! String || !_daysOfWeek.contains(entry.key),
          )) {
        throw const FormatException('Saved weekly meal plan is invalid.');
      }
      final dishes = List<String>.from(decodedDishes);
      final mealPlan = Map<String, String>.from(decodedPlan);

      if (!mounted) return;
      setState(() {
        _dishes = dishes;
        _mealPlan = mealPlan;
        _loading = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'Your saved meals could not be loaded: $error';
      });
    }
  }

  Future<bool> _saveChanges({
    required List<String> dishes,
    required Map<String, String> mealPlan,
  }) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final dishesSaved = await preferences.setString(
        _dishesKey,
        jsonEncode(dishes),
      );
      final planSaved = await preferences.setString(
        _mealPlanKey,
        jsonEncode(mealPlan),
      );
      if (!dishesSaved || !planSaved) {
        if (mounted) {
          _showMessage(
            'The browser did not accept the saved data.',
            isError: true,
          );
        }
        return false;
      }
    } on Exception catch (error) {
      if (mounted) {
        _showMessage('Could not save your changes: $error', isError: true);
      }
      return false;
    }

    if (!mounted) return false;
    setState(() {
      _dishes = dishes;
      _mealPlan = mealPlan;
    });
    return true;
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
        ),
      );
  }

  Future<String?> _showDishDialog({String? originalDish}) async {
    final formKey = GlobalKey<FormState>();
    String? dishName;
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(originalDish == null ? 'Add a favourite' : 'Edit dish'),
        content: Form(
          key: formKey,
          child: TextFormField(
            initialValue: originalDish ?? '',
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Dish name',
              hintText: 'e.g. Vegetable curry',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              final name = value?.trim() ?? '';
              if (name.isEmpty) return 'Enter a dish name.';
              final duplicate = _dishes.any(
                (dish) =>
                    dish.toLowerCase() == name.toLowerCase() &&
                    dish != originalDish,
              );
              if (duplicate) return 'That dish is already in your favourites.';
              return null;
            },
            onSaved: (value) => dishName = value?.trim(),
            onFieldSubmitted: (_) {
              if (formKey.currentState!.validate()) {
                formKey.currentState!.save();
                Navigator.pop(dialogContext, dishName);
              }
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                formKey.currentState!.save();
                Navigator.pop(dialogContext, dishName);
              }
            },
            child: Text(originalDish == null ? 'Add dish' : 'Save changes'),
          ),
        ],
      ),
    );
    return result;
  }

  Future<void> _addDish() async {
    final dish = await _showDishDialog();
    if (dish == null || !mounted) return;
    final updatedDishes = [..._dishes, dish];
    if (await _saveChanges(dishes: updatedDishes, mealPlan: _mealPlan)) {
      _showMessage('$dish added to your favourites.');
    }
  }

  Future<void> _editDish(String oldDish) async {
    final dish = await _showDishDialog(originalDish: oldDish);
    if (dish == null || !mounted) return;
    final updatedDishes = _dishes
        .map((savedDish) => savedDish == oldDish ? dish : savedDish)
        .toList();
    final updatedPlan = _mealPlan.map(
      (day, savedDish) =>
          MapEntry(day, savedDish == oldDish ? dish : savedDish),
    );
    if (await _saveChanges(dishes: updatedDishes, mealPlan: updatedPlan)) {
      _showMessage('Dish updated.');
    }
  }

  Future<void> _removeDish(String dish) async {
    final updatedDishes =
        _dishes.where((savedDish) => savedDish != dish).toList();
    final remainsPlanned = _mealPlan.values.contains(dish);
    if (await _saveChanges(dishes: updatedDishes, mealPlan: _mealPlan)) {
      _showMessage(
        remainsPlanned
            ? '$dish removed from favourites; its planned meal was kept.'
            : '$dish removed from favourites.',
      );
    }
  }

  void _shuffleDinner() {
    if (_dishes.isEmpty) {
      _showMessage('Add a few favourite dishes before spinning the wheel.');
      return;
    }
    setState(() => _suggestion = _dishes[_random.nextInt(_dishes.length)]);
  }

  Future<void> _saveToMealPlan() async {
    final dish = _suggestion;
    if (dish == null) return;

    final day = _selectedDay;
    final existingDish = _mealPlan[day];
    if (existingDish != null && existingDish != dish) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('Replace $day’s dinner?'),
          content: Text(
            '$existingDish is already planned for $day. '
            'Replace it with $dish?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Keep current meal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Replace meal'),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }

    final updatedPlan = Map<String, String>.from(_mealPlan)
      ..[day] = dish;
    if (await _saveChanges(dishes: _dishes, mealPlan: updatedPlan)) {
      _showMessage('$dish saved for $day.');
    }
  }

  Future<void> _removePlannedMeal(String day) async {
    final updatedPlan = Map<String, String>.from(_mealPlan)..remove(day);
    if (await _saveChanges(dishes: _dishes, mealPlan: updatedPlan)) {
      _showMessage('Meal removed from $day.');
    }
  }

  Future<void> _clearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all saved meals?'),
        content: const Text(
          'This removes all favourite dishes and the entire weekly meal plan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    if (await _saveChanges(dishes: [], mealPlan: {})) {
      setState(() => _suggestion = null);
      _showMessage('All saved dishes and meals were cleared.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _loadError != null
                ? _LoadError(message: _loadError!, onRetry: _loadData)
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 780),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 27,
                                backgroundColor: colors.primaryContainer,
                                child: Icon(
                                  Icons.restaurant_menu,
                                  color: colors.primary,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Dinner Idea Wheel',
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall
                                          ?.copyWith(fontWeight: FontWeight.w800),
                                    ),
                                    Text(
                                      'A little inspiration for tonight.',
                                      style: TextStyle(color: colors.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Clear all saved data',
                                onPressed: _clearAll,
                                icon: const Icon(Icons.delete_sweep_outlined),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          _buildSuggestionCard(context),
                          const SizedBox(height: 24),
                          _buildFavouritesSection(context),
                          const SizedBox(height: 24),
                          _buildMealPlanSection(context),
                          const SizedBox(height: 16),
                          Text(
                            'Your dishes and meal plan are saved on this device.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }

  Widget _buildSuggestionCard(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TONIGHT’S PICK',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              _suggestion ??
                  (_dishes.isEmpty
                      ? 'Your next favourite starts here'
                      : 'What sounds good tonight?'),
              key: const ValueKey('dinner-suggestion'),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              _dishes.isEmpty
                  ? 'Add a few favourite dishes, then let the wheel choose.'
                  : _suggestion == null
                      ? 'Leave the decision to the wheel.'
                      : 'Sounds delicious. Save it to your week or spin again.',
              style: TextStyle(color: colors.onPrimaryContainer),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: _shuffleDinner,
                  icon: const Icon(Icons.casino_outlined),
                  label: Text(_suggestion == null ? 'Spin the wheel' : 'Shuffle again'),
                ),
                OutlinedButton.icon(
                  onPressed: _suggestion == null ? null : _saveToMealPlan,
                  icon: const Icon(Icons.event_available_outlined),
                  label: const Text('Save to meal plan'),
                ),
              ],
            ),
            if (_suggestion != null) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.calendar_today_outlined, size: 18),
                  const SizedBox(width: 8),
                  const Text('Plan for'),
                  const SizedBox(width: 12),
                  DropdownButton<String>(
                    value: _selectedDay,
                    underline: const SizedBox.shrink(),
                    items: _daysOfWeek
                        .map(
                          (day) => DropdownMenuItem(value: day, child: Text(day)),
                        )
                        .toList(),
                    onChanged: (day) {
                      if (day != null) setState(() => _selectedDay = day);
                    },
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFavouritesSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Favourite dishes',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                Text('${_dishes.length}'),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Add a dish',
                  onPressed: _addDish,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            if (_dishes.isEmpty)
              const Padding(
                padding: EdgeInsets.fromLTRB(4, 4, 4, 12),
                child: Text(
                  'No favourites yet. Add the meals you love to get started.',
                ),
              )
            else
              ..._dishes.map(
                (dish) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.restaurant),
                  title: Text(dish),
                  trailing: Wrap(
                    spacing: 0,
                    children: [
                      IconButton(
                        tooltip: 'Edit $dish',
                        onPressed: () => _editDish(dish),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: 'Remove $dish',
                        onPressed: () => _removeDish(dish),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _addDish,
                icon: const Icon(Icons.add),
                label: const Text('Add a dish'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMealPlanSection(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This week',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            for (final day in _daysOfWeek)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 18,
                  backgroundColor: colors.secondaryContainer,
                  child: Text(day.substring(0, 1)),
                ),
                title: Text(day),
                subtitle: Text(_mealPlan[day] ?? 'Nothing planned yet'),
                trailing: _mealPlan.containsKey(day)
                    ? IconButton(
                        tooltip: 'Remove meal for $day',
                        onPressed: () => _removePlannedMeal(day),
                        icon: const Icon(Icons.close),
                      )
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
