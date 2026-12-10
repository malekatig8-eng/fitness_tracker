import 'package:flutter/material.dart';

import 'app_nav.dart';
import 'build_a_routine.dart';
import 'exercise_detail.dart';
import 'exercise_images.dart';
import 'forma_theme.dart';

// Routines creees avec "Save routine".
// La liste est en dehors de la page pour rester en memoire
// quand on quitte Routines et qu'on y revient.
List<RoutineData> savedRoutines = [];

// Routines de Discover marquées avec le coeur.
List<RoutineData> likedRoutines = [];

class RoutineLibrary extends ChangeNotifier {
  bool isLiked(String title) {
    for (final routine in likedRoutines) {
      if (routine.title == title) return true;
    }
    return false;
  }

  void changed() => notifyListeners();

  bool isCreated(RoutineData routine) {
    for (final saved in savedRoutines) {
      if (identical(saved, routine)) return true;
    }
    return false;
  }

  void refreshCreated(RoutineData routine) {
    if (!isCreated(routine)) return;
    routine.level =
        '${routine.exercises.length} exercises · About ${routine.exercises.length * 9} min';
    var equipment = '';
    for (final exercise in routine.exercises) {
      equipment = equipment.isEmpty
          ? exercise.name
          : '$equipment · ${exercise.name}';
    }
    routine.equipment = equipment.isEmpty ? 'No exercises' : equipment;
  }

  void removeExercise(RoutineData routine, Exercise exercise) {
    routine.exercises.remove(exercise);
    refreshCreated(routine);
    changed();
  }

  void deleteCreated(RoutineData routine) {
    savedRoutines.remove(routine);
    changed();
  }

  void addCreated(RoutineData routine) {
    savedRoutines.insert(0, routine);
    changed();
  }

  void toggleLike(RoutineData source) {
    for (var i = 0; i < likedRoutines.length; i++) {
      if (likedRoutines[i].title == source.title) {
        likedRoutines.removeAt(i);
        changed();
        return;
      }
    }
    final copy = <Exercise>[];
    for (final exercise in source.exercises) {
      copy.add(
        Exercise(
          exercise.name,
          exercise.sets,
          exercise.reps,
          exercise.rest,
          exercise.weight,
          false,
        ),
      );
    }
    likedRoutines.insert(
      0,
      RoutineData(
        source.title,
        source.level,
        source.equipment,
        source.description,
        copy,
      ),
    );
    changed();
  }
}

final routineLibrary = RoutineLibrary();

// Routines proposées sur la page Routines.
final List<RoutineData> discoverRoutines = [
  RoutineData(
    'Full body foundations',
    'Beginner · 40 min',
    'Dumbbells · Bench',
    'A balanced, beginner-friendly strength routine.',
    [
      Exercise('Goblet squat', '3', '10-12', '90s', '', false),
      Exercise('Romanian deadlift', '3', '8-10', '90s', '', false),
      Exercise('Shoulder press', '3', '8-10', '60s', '', false),
      Exercise('Lat pulldown', '3', '10-12', '60s', '', false),
    ],
  ),
  RoutineData(
    'Lower body focus',
    'Intermediate · 45 min',
    'Dumbbells · Barbell · Bench',
    'Build lower-body strength with targeted, compound lifts.',
    [
      Exercise('Hip thrust', '4', '10-12', '90s', '20', false),
      Exercise('Romanian deadlift', '3', '8-10', '90s', '', false),
      Exercise('Bulgarian split squat', '3', '8-10', '90s', '', false),
      Exercise('Goblet squat', '3', '10-12', '90s', '', false),
      Exercise('Calf raise', '3', '12-15', '60s', '', false),
    ],
  ),
  RoutineData(
    'Upper body strength',
    'Intermediate · 40 min',
    'Dumbbells · Cable machine',
    'Build strength and definition in your upper body.',
    [
      Exercise('Lat pulldown', '4', '8-10', '90s', '', false),
      Exercise('Shoulder press', '4', '6-8', '90s', '', false),
    ],
  ),
];

Future<String?> askNewRoutineName(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (context) => const RoutineNameDialog(confirmLabel: 'Create'),
  );
}

Widget routineChoiceTile(BuildContext context, RoutineData routine) {
  final forma = context.forma;
  return ListTile(
    title: Text(routine.title, style: TextStyle(color: forma.text)),
    subtitle: Text(
      '${routine.exercises.length} exercises',
      style: TextStyle(color: forma.muted),
    ),
    onTap: () => Navigator.pop(context, routine),
  );
}

Future<void> chooseRoutineForExercises(
  BuildContext context,
  List<String> names,
) async {
  if (names.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Select an exercise first')),
    );
    return;
  }

  final target = await showModalBottomSheet<RoutineData>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.forma.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (context) {
      final forma = context.forma;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                child: Text(
                  'Add to a routine',
                  style: TextStyle(
                    color: forma.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (savedRoutines.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                  child: Text('My routines', style: TextStyle(color: forma.muted)),
                ),
              for (final routine in savedRoutines) routineChoiceTile(context, routine),
              if (likedRoutines.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                  child: Text(
                    'Saved routines',
                    style: TextStyle(color: forma.muted),
                  ),
                ),
              for (final routine in likedRoutines)
                ListTile(
                  leading: Icon(Icons.favorite, color: forma.primary, size: 18),
                  title: Text(routine.title, style: TextStyle(color: forma.text)),
                  subtitle: Text(
                    '${routine.exercises.length} exercises',
                    style: TextStyle(color: forma.muted),
                  ),
                  onTap: () => Navigator.pop(context, routine),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                child: Text('Discover', style: TextStyle(color: forma.muted)),
              ),
              for (final routine in discoverRoutines)
                routineChoiceTile(context, routine),
              ListTile(
                leading: Icon(Icons.add_rounded, color: forma.primary),
                title: Text(
                  'New routine',
                  style: TextStyle(color: forma.text, fontWeight: FontWeight.w700),
                ),
                onTap: () async {
                  final name = await askNewRoutineName(context);
                  if (!context.mounted || name == null) return;
                  final routine = RoutineData(
                    name,
                    '0 exercises · About 0 min',
                    '',
                    'Saved routine',
                    [],
                  );
                  routineLibrary.addCreated(routine);
                  Navigator.pop(context, routine);
                },
              ),
            ],
          ),
        ),
      );
    },
  );
  if (target == null || !context.mounted) return;

  var added = 0;
  for (final name in names) {
    var already = false;
    for (final exercise in target.exercises) {
      if (exercise.name == name) already = true;
    }
    if (already) continue;
    target.exercises.add(Exercise(name, '3', '10-12', '90s', '', false));
    added++;
  }
  routineLibrary.refreshCreated(target);
  routineLibrary.changed();
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        added == 0 ? 'Already in ${target.title}' : 'Added to ${target.title}',
      ),
    ),
  );
}

// Page des routines proposées. Les routines enregistrées sont dans le profil.
class RoutinesPage extends StatefulWidget {
  const RoutinesPage({super.key});

  @override
  State<RoutinesPage> createState() => _RoutinesPageState();
}

class _RoutinesPageState extends State<RoutinesPage> {
  Future<void> openBuilder() async {
    final result = await Navigator.push<RoutineData>(
      context,
      MaterialPageRoute(
        builder: (context) => const BuildRoutinePage(),
      ),
    );
    if (result == null || !mounted) {
      return;
    }
    savedRoutines.insert(0, result);
    routineLibrary.changed();
    openAppPage(context, '/profile');
  }

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;

    return Scaffold(
      backgroundColor: forma.background,
      appBar: AppBar(
        title: const Text('Routines'),
        actions: [
          const FormaThemeButton(),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              tooltip: 'Create a routine',
              onPressed: openBuilder,
              style: IconButton.styleFrom(
                backgroundColor: forma.primary,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.add_rounded),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Discover',
                style: TextStyle(
                  color: forma.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 8),
              itemCount: discoverRoutines.length,
              itemBuilder: (context, index) {
                return RoutineCard(
                  routine: discoverRoutines[index],
                  showFavorite: true,
                  isFavorite: routineLibrary.isLiked(discoverRoutines[index].title),
                  onFavorite: () {
                    routineLibrary.toggleLike(discoverRoutines[index]);
                    setState(() {});
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Material(
              color: forma.chip,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: openBuilder,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_rounded, color: forma.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Create a routine',
                        style: TextStyle(
                          color: forma.primary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: FormaBottomNav(
        currentIndex: 1,
        onTap: (index) => openMainTab(context, index, 1),
      ),
    );
  }
}

String? difficultyOf(String level) {
  final head = level.split('·').first.trim();
  const known = ['Beginner', 'Intermediate', 'Advanced'];
  if (known.contains(head)) return head;
  return null;
}

Future<bool> confirmAction(
  BuildContext context,
  String title,
  String message,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final forma = dialogContext.forma;
      return AlertDialog(
        backgroundColor: forma.surface,
        title: Text(
          title,
          style: TextStyle(color: forma.text, fontWeight: FontWeight.w800),
        ),
        content: Text(message, style: TextStyle(color: forma.text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );
  return result == true;
}

Future<void> confirmDeleteRoutine(
  BuildContext context,
  RoutineData routine, {
  bool pop = false,
}) async {
  final ok = await confirmAction(
    context,
    'Delete routine',
    'Delete ${routine.title}?',
  );
  if (!ok || !context.mounted) return;
  routineLibrary.deleteCreated(routine);
  if (pop && context.mounted) {
    Navigator.pop(context);
  }
}

// ---------------------------------------------------------
// WIDGET REUTILISABLE : une carte de routine (StatelessWidget)
// ---------------------------------------------------------
class RoutineCard extends StatelessWidget {
  final RoutineData routine;
  final bool showFavorite;
  final bool isFavorite;
  final bool canDelete;
  final VoidCallback? onFavorite;

  const RoutineCard({
    super.key,
    required this.routine,
    this.showFavorite = false,
    this.isFavorite = false,
    this.canDelete = false,
    this.onFavorite,
  });

  void openRoutine(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RoutineDetailPage(routine: routine),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final badge = difficultyOf(routine.level);
    final imageName =
        routine.exercises.isEmpty ? '' : routine.exercises.first.name;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => openRoutine(context),
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            padding: const EdgeInsets.all(12),
            decoration: formaCard(context),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: imageName.isEmpty
                      ? Container(
                          width: 92,
                          height: 104,
                          color: forma.chip,
                          child: Icon(Icons.fitness_center, color: forma.primary),
                        )
                      : Image.asset(
                          imageForExercise(imageName),
                          width: 92,
                          height: 104,
                          fit: BoxFit.cover,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        routine.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: forma.text,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        routine.level,
                        style: TextStyle(color: forma.muted, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.fitness_center, size: 14, color: forma.muted),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              routine.equipment,
                              style: TextStyle(fontSize: 12, color: forma.muted),
                            ),
                          ),
                        ],
                      ),
                      if (badge != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: forma.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            badge,
                            style: TextStyle(
                              color: forma.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        routine.description,
                        style: TextStyle(
                          fontSize: 13,
                          color: forma.muted,
                          height: 1.3,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Row(
                          children: [
                            TextButton(
                              onPressed: () => openRoutine(context),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 0),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text('Use routine'),
                            ),
                            const Spacer(),
                            if (canDelete)
                              IconButton(
                                tooltip: 'Delete routine',
                                visualDensity: VisualDensity.compact,
                                onPressed: () => confirmDeleteRoutine(context, routine),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Color(0xFFE15A6A),
                                ),
                              ),
                            if (showFavorite)
                              IconButton(
                                tooltip: isFavorite
                                    ? 'Remove from saved'
                                    : 'Save routine',
                                visualDensity: VisualDensity.compact,
                                onPressed: onFavorite,
                                icon: Icon(
                                  isFavorite
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: forma.primary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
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

// Page ouverte par "Use routine" : la routine et tous ses exercices
class RoutineDetailPage extends StatelessWidget {
  final RoutineData routine;

  const RoutineDetailPage({super.key, required this.routine});

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;

    return Scaffold(
      backgroundColor: forma.background,
      appBar: AppBar(
        title: Text(
          routine.title,
          style: const TextStyle(fontSize: 20),
        ),
        actions: [
          if (routineLibrary.isCreated(routine))
            IconButton(
              tooltip: 'Delete routine',
              onPressed: () => confirmDeleteRoutine(context, routine, pop: true),
              icon: const Icon(Icons.delete_outline),
            ),
          const FormaThemeButton(),
        ],
      ),
      body: ListenableBuilder(
        listenable: routineLibrary,
        builder: (context, _) {
          return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(routine.level, style: TextStyle(fontSize: 15, color: forma.muted)),
          const SizedBox(height: 8),
          Text(
            routine.description,
            style: TextStyle(fontSize: 15, color: forma.text, height: 1.4),
          ),
          const SizedBox(height: 20),
          Text(
            '${routine.exercises.length} exercises',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: forma.text,
            ),
          ),
          const SizedBox(height: 8),
          for (var e in routine.exercises)
            buildExercise(
              context,
              e,
              routineLibrary.isCreated(routine),
            ),
        ],
          );
        },
      ),
    );
  }

  Widget buildExercise(BuildContext context, Exercise e, bool canDelete) {
    final forma = context.forma;
    String details = '${e.sets} sets × ${e.reps} reps · Rest ${e.rest}';
    if (e.weight != '') {
      details = '$details · ${e.weight} kg';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => openExercisePage(context, e.name),
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(10),
          decoration: formaCard(context),
          child: Row(
            children: [
              ExerciseImage(
                name: e.name,
                width: 84,
                height: 68,
                radius: 10,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: forma.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(details, style: TextStyle(color: forma.muted, fontSize: 13)),
                  ],
                ),
              ),
              if (canDelete)
                IconButton(
                  tooltip: 'Remove exercise',
                  visualDensity: VisualDensity.compact,
                  onPressed: () async {
                    final ok = await confirmAction(
                      context,
                      'Remove exercise',
                      'Remove ${e.name} from this routine?',
                    );
                    if (!ok) return;
                    routineLibrary.removeExercise(routine, e);
                  },
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Color(0xFFE15A6A),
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
