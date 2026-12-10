import 'package:flutter/material.dart';

import 'build_a_routine.dart';
import 'session.dart';
import 'exercise_detail.dart';
import 'forma_theme.dart';
import 'routines.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  int index = 0;

  void logout() {
    session.signOut();
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final titles = ['Exercises', 'Routines', 'Users'];
    return Scaffold(
      backgroundColor: forma.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(titles[index]),
        actions: [
          const FormaThemeButton(),
          TextButton(
            onPressed: logout,
            child: const Text('Log out'),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          exerciseCatalogUpdates,
          routineLibrary,
          session,
        ]),
        builder: (context, _) {
          if (index == 0) return _exerciseList(context);
          if (index == 1) return _routineList(context);
          return _userOverview(context);
        },
      ),
      bottomNavigationBar: _AdminNav(
        current: index,
        onTap: (value) => setState(() => index = value),
      ),
    );
  }

  Widget _exerciseList(BuildContext context) {
    final forma = context.forma;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeader(
            title: 'Catalog',
            onAdd: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminExercisePage(),
                ),
              );
            },
          ),
          if (exerciseCatalog.isEmpty)
            Text('No exercises', style: TextStyle(color: forma.muted))
          else
            for (final info in exerciseCatalog)
              _AdminTile(
                title: info.name,
                subtitle: info.muscles,
                onEdit: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AdminExercisePage(exercise: info),
                    ),
                  );
                },
                onDelete: () => deleteExercise(context, info),
              ),
        ],
      ),
    );
  }

  Widget _routineList(BuildContext context) {
    final forma = context.forma;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeader(
            title: 'Discover',
            onAdd: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminRoutinePage(),
                ),
              );
            },
          ),
          if (discoverRoutines.isEmpty)
            Text('No routines', style: TextStyle(color: forma.muted))
          else
            for (final routine in discoverRoutines)
              _AdminTile(
                title: routine.title,
                subtitle: '${routine.exercises.length} exercises · ${routine.level}',
                onEdit: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AdminRoutinePage(routine: routine),
                    ),
                  );
                },
                onDelete: () => deleteDiscoverRoutine(context, routine),
              ),
        ],
      ),
    );
  }

  Widget _userOverview(BuildContext context) {
    final forma = context.forma;
    final users = session.accounts.length;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: formaCard(context, radius: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Users on the platform',
                  style: TextStyle(color: forma.muted, fontSize: 14),
                ),
                const SizedBox(height: 6),
                Text(
                  '$users',
                  style: TextStyle(
                    color: forma.text,
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Platform',
            style: TextStyle(
              color: forma.text,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          _PlatformChart(
            users: users,
            exercises: exerciseCatalog.length,
            routines: discoverRoutines.length,
          ),
          const SizedBox(height: 22),
          Text(
            'Accounts',
            style: TextStyle(
              color: forma.text,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          if (session.accounts.isEmpty)
            Text('No users yet', style: TextStyle(color: forma.muted))
          else
            for (final account in session.accounts)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: formaCard(context, radius: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        account.name,
                        style: TextStyle(
                          color: forma.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        account.email,
                        style: TextStyle(color: forma.muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _AdminNav extends StatelessWidget {
  final int current;
  final ValueChanged<int> onTap;

  const _AdminNav({required this.current, required this.onTap});

  static const _items = [
    (Icons.fitness_center_rounded, 'Exercises'),
    (Icons.layers_rounded, 'Routines'),
    (Icons.people_alt_rounded, 'Users'),
  ];

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return Material(
      color: forma.navBackground,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: forma.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
            child: Row(
              children: [
                for (var i = 0; i < _items.length; i++)
                  Expanded(
                    child: InkWell(
                      onTap: () => onTap(i),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _items[i].$1,
                              color: current == i ? forma.primary : forma.muted,
                              size: 24,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _items[i].$2,
                              style: TextStyle(
                                color: current == i ? forma.primary : forma.muted,
                                fontSize: 11,
                                fontWeight: current == i
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlatformChart extends StatelessWidget {
  final int users;
  final int exercises;
  final int routines;

  const _PlatformChart({
    required this.users,
    required this.exercises,
    required this.routines,
  });

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final maxValue = [users, exercises, routines, 1].reduce(
      (a, b) => a > b ? a : b,
    );
    final rows = [
      ('Users', users, forma.primary),
      ('Exercises', exercises, const Color(0xFF8D72FF)),
      ('Routines', routines, const Color(0xFFB49CFF)),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      decoration: formaCard(context, radius: 18),
      child: Column(
        children: [
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 84,
                    child: Text(
                      row.$1,
                      style: TextStyle(color: forma.text, fontSize: 13),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: row.$2 / maxValue,
                        minHeight: 12,
                        backgroundColor: forma.chip,
                        color: row.$3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 28,
                    child: Text(
                      '${row.$2}',
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        color: forma.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onAdd;

  const _SectionHeader({required this.title, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: forma.text,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _AdminTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AdminTile({
    required this.title,
    required this.subtitle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
        decoration: formaCard(context, radius: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: forma.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(color: forma.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Edit',
              onPressed: onEdit,
              icon: Icon(Icons.edit_outlined, color: forma.primary),
            ),
            IconButton(
              tooltip: 'Delete',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline, color: Color(0xFFE15A6A)),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> deleteExercise(BuildContext context, ExerciseInfo info) async {
  final ok = await confirmAction(
    context,
    'Delete exercise',
    'Delete ${info.name}?',
  );
  if (!ok) return;
  final name = info.name;
  exerciseCatalog.remove(info);
  for (final routine in discoverRoutines) {
    routine.exercises.removeWhere((exercise) => exercise.name == name);
  }
  exerciseCatalogUpdates.changed();
  routineLibrary.changed();
}

Future<void> deleteDiscoverRoutine(BuildContext context, RoutineData routine) async {
  final ok = await confirmAction(
    context,
    'Delete routine',
    'Delete ${routine.title} from Discover?',
  );
  if (!ok) return;
  discoverRoutines.remove(routine);
  routineLibrary.changed();
}

class AdminExercisePage extends StatefulWidget {
  final ExerciseInfo? exercise;

  const AdminExercisePage({super.key, this.exercise});

  @override
  State<AdminExercisePage> createState() => _AdminExercisePageState();
}

class _AdminExercisePageState extends State<AdminExercisePage> {
  late final TextEditingController nameController;
  late final TextEditingController musclesController;
  late final TextEditingController equipmentController;
  late final TextEditingController descriptionController;
  String? error;

  @override
  void initState() {
    super.initState();
    final exercise = widget.exercise;
    nameController = TextEditingController(text: exercise?.name ?? '');
    musclesController = TextEditingController(text: exercise?.muscles ?? '');
    equipmentController = TextEditingController(text: exercise?.equipment ?? '');
    descriptionController = TextEditingController(text: exercise?.description ?? '');
  }

  @override
  void dispose() {
    nameController.dispose();
    musclesController.dispose();
    equipmentController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void save() {
    final name = nameController.text.trim();
    if (name.isEmpty) {
      setState(() {
        error = 'Enter a name';
      });
      return;
    }
    for (final info in exerciseCatalog) {
      if (info != widget.exercise && info.name.toLowerCase() == name.toLowerCase()) {
        setState(() {
          error = 'This exercise already exists';
        });
        return;
      }
    }

    final updated = ExerciseInfo(
      name,
      musclesController.text.trim(),
      equipmentController.text.trim(),
      descriptionController.text.trim().isEmpty
          ? 'A strength exercise you can add to your routine.'
          : descriptionController.text.trim(),
    );
    final previous = widget.exercise;
    if (previous == null) {
      exerciseCatalog.add(updated);
    } else {
      final index = exerciseCatalog.indexOf(previous);
      final oldName = previous.name;
      exerciseCatalog[index] = updated;
      if (oldName != name) {
        for (final routine in discoverRoutines) {
          for (final exercise in routine.exercises) {
            if (exercise.name == oldName) exercise.name = name;
          }
        }
        routineLibrary.changed();
      }
    }
    exerciseCatalogUpdates.changed();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return Scaffold(
      backgroundColor: forma.background,
      appBar: AppBar(
        title: Text(widget.exercise == null ? 'Add exercise' : 'Edit exercise'),
        actions: const [FormaThemeButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          _AdminField(label: 'Name', controller: nameController, errorText: error),
          _AdminField(label: 'Muscles', controller: musclesController),
          _AdminField(label: 'Equipment', controller: equipmentController),
          _AdminField(
            label: 'Description',
            controller: descriptionController,
            maxLines: 4,
          ),
          const SizedBox(height: 12),
          FormaPrimaryButton(label: 'Save', onPressed: save),
        ],
      ),
    );
  }
}

class AdminRoutinePage extends StatefulWidget {
  final RoutineData? routine;

  const AdminRoutinePage({super.key, this.routine});

  @override
  State<AdminRoutinePage> createState() => _AdminRoutinePageState();
}

class _AdminRoutinePageState extends State<AdminRoutinePage> {
  late final TextEditingController titleController;
  late final TextEditingController levelController;
  late final TextEditingController equipmentController;
  late final TextEditingController descriptionController;
  late final Set<String> chosen;
  String? error;

  @override
  void initState() {
    super.initState();
    final routine = widget.routine;
    titleController = TextEditingController(text: routine?.title ?? '');
    levelController = TextEditingController(text: routine?.level ?? '');
    equipmentController = TextEditingController(text: routine?.equipment ?? '');
    descriptionController = TextEditingController(text: routine?.description ?? '');
    chosen = {
      for (final exercise in routine?.exercises ?? <Exercise>[]) exercise.name,
    };
  }

  @override
  void dispose() {
    titleController.dispose();
    levelController.dispose();
    equipmentController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void save() {
    final title = titleController.text.trim();
    if (title.isEmpty) {
      setState(() {
        error = 'Enter a name';
      });
      return;
    }
    final exercises = <Exercise>[];
    for (final info in exerciseCatalog) {
      if (!chosen.contains(info.name)) continue;
      Exercise? previous;
      for (final exercise in widget.routine?.exercises ?? <Exercise>[]) {
        if (exercise.name == info.name) previous = exercise;
      }
      exercises.add(
        previous ?? Exercise(info.name, '3', '10-12', '90s', '', false),
      );
    }
    final level = levelController.text.trim().isEmpty
        ? 'Custom'
        : levelController.text.trim();
    final equipment = equipmentController.text.trim().isEmpty
        ? 'No equipment'
        : equipmentController.text.trim();
    final description = descriptionController.text.trim().isEmpty
        ? 'Discover routine'
        : descriptionController.text.trim();

    final current = widget.routine;
    if (current == null) {
      discoverRoutines.insert(
        0,
        RoutineData(title, level, equipment, description, exercises),
      );
    } else {
      current.title = title;
      current.level = level;
      current.equipment = equipment;
      current.description = description;
      current.exercises
        ..clear()
        ..addAll(exercises);
    }
    routineLibrary.changed();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return Scaffold(
      backgroundColor: forma.background,
      appBar: AppBar(
        title: Text(widget.routine == null ? 'Add routine' : 'Edit routine'),
        actions: const [FormaThemeButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          _AdminField(label: 'Name', controller: titleController, errorText: error),
          _AdminField(label: 'Level', controller: levelController),
          _AdminField(label: 'Equipment', controller: equipmentController),
          _AdminField(
            label: 'Description',
            controller: descriptionController,
            maxLines: 3,
          ),
          const SizedBox(height: 8),
          Text(
            'Exercises',
            style: TextStyle(
              color: forma.text,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          for (final info in exerciseCatalog)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: chosen.contains(info.name),
              activeColor: forma.primary,
              title: Text(info.name, style: TextStyle(color: forma.text)),
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    chosen.add(info.name);
                  } else {
                    chosen.remove(info.name);
                  }
                });
              },
            ),
          const SizedBox(height: 12),
          FormaPrimaryButton(label: 'Save', onPressed: save),
        ],
      ),
    );
  }
}

class _AdminField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? errorText;
  final int maxLines;

  const _AdminField({
    required this.label,
    required this.controller,
    this.errorText,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: forma.text, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            maxLines: maxLines,
            style: TextStyle(color: forma.text),
            decoration: InputDecoration(errorText: errorText),
          ),
        ],
      ),
    );
  }
}
