import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_nav.dart';
import 'forma_theme.dart';
import 'routines.dart';
import 'session.dart';

class LoggedActivity {
  final String name;
  final int minutes;
  final int calories;
  final int steps;
  final DateTime date;

  const LoggedActivity({
    required this.name,
    required this.minutes,
    required this.calories,
    required this.steps,
    required this.date,
  });
}

class ActivityLog extends ChangeNotifier {
  final List<LoggedActivity> items = [];
  int calorieGoal = 500;
  int minuteGoal = 45;
  int stepGoal = 8000;

  int get calories => items.fold(0, (sum, item) => sum + item.calories);
  int get minutes => items.fold(0, (sum, item) => sum + item.minutes);
  int get steps => items.fold(0, (sum, item) => sum + item.steps);

  void add(LoggedActivity activity) {
    items.insert(0, activity);
    notifyListeners();
  }

  void updateGoals({
    required int calories,
    required int minutes,
    required int steps,
  }) {
    calorieGoal = calories;
    minuteGoal = minutes;
    stepGoal = steps;
    notifyListeners();
  }
}

final activityLog = ActivityLog();

String formatActivityDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '${date.day} ${months[date.month - 1]} · $hour:$minute';
}

class AddActivityPage extends StatefulWidget {
  const AddActivityPage({super.key});

  @override
  State<AddActivityPage> createState() => _AddActivityPageState();
}

class _AddActivityPageState extends State<AddActivityPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController minutesController = TextEditingController();
  final TextEditingController caloriesController = TextEditingController();
  final TextEditingController stepsController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    minutesController.dispose();
    caloriesController.dispose();
    stepsController.dispose();
    super.dispose();
  }

  void save() {
    final name = nameController.text.trim();
    final minutes = int.tryParse(minutesController.text.trim());
    final calories = int.tryParse(caloriesController.text.trim());
    final stepsText = stepsController.text.trim();
    final steps = stepsText.isEmpty ? 0 : int.tryParse(stepsText);

    if (name.isEmpty || minutes == null || calories == null || steps == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a name, minutes and calories')),
      );
      return;
    }
    if (minutes < 0 || calories < 0 || steps < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Values cannot be negative')),
      );
      return;
    }

    activityLog.add(
      LoggedActivity(
        name: name,
        minutes: minutes,
        calories: calories,
        steps: steps,
        date: DateTime.now(),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return Scaffold(
      backgroundColor: forma.background,
      appBar: AppBar(
        title: const Text('Add activity', style: TextStyle(fontSize: 22)),
        actions: const [FormaThemeButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            'Log a workout, a walk or any session you finished.',
            style: TextStyle(color: forma.muted, height: 1.4),
          ),
          const SizedBox(height: 20),
          const _FieldLabel('Activity name'),
          const SizedBox(height: 8),
          TextField(
            controller: nameController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'e.g. Lower body'),
          ),
          const SizedBox(height: 16),
          const _FieldLabel('Duration (min)'),
          const SizedBox(height: 8),
          TextField(
            controller: minutesController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(hintText: '45'),
          ),
          const SizedBox(height: 16),
          const _FieldLabel('Calories'),
          const SizedBox(height: 8),
          TextField(
            controller: caloriesController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(hintText: '250'),
          ),
          const SizedBox(height: 16),
          const _FieldLabel('Steps (optional)'),
          const SizedBox(height: 8),
          TextField(
            controller: stepsController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(hintText: '0'),
          ),
          const SizedBox(height: 28),
          FormaPrimaryButton(label: 'Save activity', onPressed: save),
        ],
      ),
    );
  }
}

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return Scaffold(
      backgroundColor: forma.background,
      appBar: AppBar(
        title: const Text('History', style: TextStyle(fontSize: 22)),
        actions: const [FormaThemeButton()],
      ),
      body: ListenableBuilder(
        listenable: activityLog,
        builder: (context, _) {
          if (activityLog.items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.history, size: 42, color: forma.primary),
                    const SizedBox(height: 12),
                    Text(
                      'No activity yet',
                      style: TextStyle(
                        color: forma.text,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Sessions you save will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: forma.muted),
                    ),
                    const SizedBox(height: 20),
                    FormaPrimaryButton(
                      label: 'Add activity',
                      expand: false,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddActivityPage(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: activityLog.items.length,
            itemBuilder: (context, index) {
              final item = activityLog.items[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: formaCard(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: TextStyle(
                        color: forma.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatActivityDate(item.date),
                      style: TextStyle(color: forma.muted, fontSize: 13),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${item.minutes} min · ${item.calories} kcal · ${item.steps} steps',
                      style: TextStyle(
                        color: forma.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class GoalsPage extends StatefulWidget {
  const GoalsPage({super.key});

  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  late final TextEditingController caloriesController;
  late final TextEditingController minutesController;
  late final TextEditingController stepsController;

  @override
  void initState() {
    super.initState();
    caloriesController = TextEditingController(text: '${activityLog.calorieGoal}');
    minutesController = TextEditingController(text: '${activityLog.minuteGoal}');
    stepsController = TextEditingController(text: '${activityLog.stepGoal}');
  }

  @override
  void dispose() {
    caloriesController.dispose();
    minutesController.dispose();
    stepsController.dispose();
    super.dispose();
  }

  void save() {
    final calories = int.tryParse(caloriesController.text.trim());
    final minutes = int.tryParse(minutesController.text.trim());
    final steps = int.tryParse(stepsController.text.trim());
    if (calories == null || minutes == null || steps == null || calories < 0 || minutes < 0 || steps < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a goal for each field')),
      );
      return;
    }
    activityLog.updateGoals(calories: calories, minutes: minutes, steps: steps);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Goals saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return Scaffold(
      backgroundColor: forma.background,
      appBar: AppBar(
        title: const Text('Goals', style: TextStyle(fontSize: 22)),
        actions: const [FormaThemeButton()],
      ),
      body: ListenableBuilder(
        listenable: activityLog,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Text(
                'Set what you want to reach. Progress uses the activities you log.',
                style: TextStyle(color: forma.muted, height: 1.4),
              ),
              const SizedBox(height: 20),
              _GoalField(
                label: 'Calorie goal',
                controller: caloriesController,
                value: activityLog.calories,
                goal: activityLog.calorieGoal,
                unit: 'kcal',
              ),
              const SizedBox(height: 16),
              _GoalField(
                label: 'Workout time goal',
                controller: minutesController,
                value: activityLog.minutes,
                goal: activityLog.minuteGoal,
                unit: 'min',
              ),
              const SizedBox(height: 16),
              _GoalField(
                label: 'Steps goal',
                controller: stepsController,
                value: activityLog.steps,
                goal: activityLog.stepGoal,
                unit: 'steps',
              ),
              const SizedBox(height: 28),
              FormaPrimaryButton(label: 'Save goals', onPressed: save),
            ],
          );
        },
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  final VoidCallback onLogout;

  const ProfilePage({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return Scaffold(
      backgroundColor: forma.background,
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(fontSize: 22)),
        actions: const [FormaThemeButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Center(
            child: Container(
              width: 84,
              height: 84,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: forma.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: Text(
                session.name.isEmpty ? '?' : session.name[0].toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              session.name,
              style: TextStyle(
                color: forma.text,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              'Signed in',
              style: TextStyle(color: forma.muted, fontSize: 14),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: formaCard(context),
            child: Column(
              children: [
                _ProfileRow(label: 'Name', value: session.name),
                Divider(color: forma.border, height: 24),
                _ProfileRow(
                  label: 'Activities logged',
                  value: '${activityLog.items.length}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          ListenableBuilder(
            listenable: routineLibrary,
            builder: (context, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'My routines',
                    style: TextStyle(
                      color: forma.text,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (savedRoutines.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'Aucune routine pour le moment',
                        style: TextStyle(color: forma.muted),
                      ),
                    )
                  else
                    for (final routine in savedRoutines)
                      RoutineCard(routine: routine, canDelete: true),
                  const SizedBox(height: 20),
                  Text(
                    'Saved routines',
                    style: TextStyle(
                      color: forma.text,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (likedRoutines.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'No saved routines yet',
                        style: TextStyle(color: forma.muted),
                      ),
                    )
                  else
                    for (final routine in likedRoutines)
                      RoutineCard(
                        routine: routine,
                        showFavorite: true,
                        isFavorite: true,
                        onFavorite: () => routineLibrary.toggleLike(routine),
                      ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          FormaPrimaryButton(
            label: 'Log out',
            onPressed: () {
              session.signOut();
              onLogout();
            },
          ),
        ],
      ),
      bottomNavigationBar: FormaBottomNav(
        currentIndex: 3,
        onTap: (index) => openMainTab(context, index, 3),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: context.forma.text,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _GoalField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final int value;
  final int goal;
  final String unit;

  const _GoalField({
    required this.label,
    required this.controller,
    required this.value,
    required this.goal,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final progress = goal <= 0 ? 0.0 : (value / goal).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: forma.text, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: forma.chip,
            color: forma.primary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$value / $goal $unit',
          style: TextStyle(color: forma.muted, fontSize: 12),
        ),
      ],
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return Row(
      children: [
        Expanded(
          child: Text(label, style: TextStyle(color: forma.muted)),
        ),
        Text(
          value,
          style: TextStyle(color: forma.text, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
