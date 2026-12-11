import 'routine.dart';

class WorkoutSet {
  final int repetitions;
  final double weight;

  const WorkoutSet({required this.repetitions, required this.weight});
}

class PerformedExercise {
  final String exerciseId;
  final String name;
  final List<WorkoutSet> sets;

  const PerformedExercise({
    required this.exerciseId,
    required this.name,
    required this.sets,
  });
}

class Workout {
  final String id;
  final String userId;
  final String? routineId;
  final String routineName;
  final DateTime date;
  final int durationSeconds;
  final List<PerformedExercise> exercises;

  const Workout({
    required this.id,
    required this.userId,
    required this.routineId,
    required this.routineName,
    required this.date,
    required this.durationSeconds,
    required this.exercises,
  });

  factory Workout.fromRoutine({
    required String id,
    required String userId,
    required RoutineData routine,
    required DateTime date,
    required int durationSeconds,
    required List<PerformedExercise> exercises,
  }) {
    return Workout(
      id: id,
      userId: userId,
      routineId: routine.id,
      routineName: routine.title,
      date: date,
      durationSeconds: durationSeconds,
      exercises: exercises,
    );
  }
}
