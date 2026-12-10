import 'package:flutter/material.dart';

import 'exercise_images.dart';
import 'forma_theme.dart';

typedef AddExercisesAction = Future<void> Function(
  BuildContext context,
  List<String> names,
);

AddExercisesAction? addExercisesToRoutine;

class ExerciseInfo {
  final String name;
  final String muscles;
  final String equipment;
  final String description;

  const ExerciseInfo(this.name, this.muscles, this.equipment, this.description);
}

class ExerciseCatalogUpdates extends ChangeNotifier {
  void changed() => notifyListeners();
}

final exerciseCatalogUpdates = ExerciseCatalogUpdates();

final exerciseCatalog = <ExerciseInfo>[
  ExerciseInfo(
    'Hip thrust',
    'Glutes · Hamstrings',
    'Barbell · Dumbbells · Bench',
    'Drive through your heels and lift your hips, squeezing the glutes at the top. A strong move for the glutes with a barbell, dumbbells or a bench.',
  ),
  ExerciseInfo(
    'Romanian deadlift',
    'Hamstrings · Glutes',
    'Dumbbells · Barbell',
    'Hinge at the hips with a flat back and lower the weight along your legs. It trains the hamstrings and glutes through a long, controlled stretch.',
  ),
  ExerciseInfo(
    'Goblet squat',
    'Quads · Glutes',
    'Dumbbell · Kettlebell',
    'Hold one weight at your chest and sit down between your hips. It builds the quads and glutes while the torso stays upright.',
  ),
  ExerciseInfo(
    'Lat pulldown',
    'Back · Biceps',
    'Cable machine',
    'Pull the bar toward your upper chest and lead with the elbows. It strengthens the back and biceps on a cable machine.',
  ),
  ExerciseInfo(
    'Shoulder press',
    'Shoulders · Triceps',
    'Dumbbells',
    'Press the dumbbells from shoulder height until the arms are extended overhead. It targets the shoulders and triceps.',
  ),
  ExerciseInfo(
    'Bulgarian split squat',
    'Quads · Glutes',
    'Dumbbells · Bench',
    'Rest the back foot on a bench and lower until the front thigh is about parallel. A single-leg squat for the quads and glutes.',
  ),
  ExerciseInfo(
    'Walking lunge',
    'Quads · Glutes',
    'Dumbbells',
    'Step forward, lower the back knee, then bring the rear foot through into the next step. It works the quads and glutes while you move.',
  ),
  ExerciseInfo(
    'Leg press',
    'Quads · Glutes',
    'Leg press',
    'Push the platform away by straightening the knees without locking them. A machine exercise for the quads and glutes.',
  ),
  ExerciseInfo(
    'Calf raise',
    'Calves',
    'Dumbbells',
    'Rise onto the balls of your feet, pause, then lower with control. It isolates the calves, with or without dumbbells.',
  ),
];

ExerciseInfo infoForExercise(String name) {
  for (final info in exerciseCatalog) {
    if (info.name == name) return info;
  }
  return ExerciseInfo(
    name,
    '',
    '',
    'A strength exercise you can add to your routine.',
  );
}

void openExercisePage(BuildContext context, String name) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => ExerciseDetailPage(info: infoForExercise(name)),
    ),
  );
}

class ExerciseImage extends StatelessWidget {
  final String name;
  final double width;
  final double height;
  final double radius;

  const ExerciseImage({
    super.key,
    required this.name,
    required this.width,
    required this.height,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: ValueKey('exercise-image-$name'),
      onTap: () => openExercisePage(context, name),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(
          imageForExercise(name),
          width: width,
          height: height,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

class ExerciseDetailPage extends StatelessWidget {
  final ExerciseInfo info;

  const ExerciseDetailPage({super.key, required this.info});

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return Scaffold(
      backgroundColor: forma.background,
      appBar: AppBar(
        title: Text(info.name, style: const TextStyle(fontSize: 20)),
        actions: const [FormaThemeButton()],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Image.asset(
              imageForExercise(info.name),
              height: 240,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            info.name,
            style: TextStyle(
              color: forma.text,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          if (info.muscles.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              info.muscles,
              style: TextStyle(
                color: forma.primary,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (info.equipment.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.fitness_center, size: 16, color: forma.muted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    info.equipment,
                    style: TextStyle(color: forma.muted, fontSize: 14),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          Text(
            'Description',
            style: TextStyle(
              color: forma.text,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            info.description,
            style: TextStyle(color: forma.text, fontSize: 15, height: 1.45),
          ),
        ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: FormaPrimaryButton(
              label: 'Add to routine',
              onPressed: () {
                final add = addExercisesToRoutine;
                if (add != null) add(context, [info.name]);
              },
            ),
          ),
          ),
        ],
      ),
    );
  }
}
