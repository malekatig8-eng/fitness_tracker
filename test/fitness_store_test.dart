import 'package:flutter_test/flutter_test.dart';

import 'package:fitness_tracker/models/routine.dart';
import 'package:fitness_tracker/models/user_profile.dart';
import 'package:fitness_tracker/models/workout.dart';
import 'package:fitness_tracker/services/fitness_store.dart';

void main() {
  test('profiles, routines and workouts stay scoped to their user', () {
    final store = FitnessStore.instance;
    store.signOut();

    final firstUser = store.signInLocally('fittrack-first@example.com');
    expect(store.needsProfileSetup, isTrue);
    store.saveProfile(
      UserProfile(
        userId: firstUser.userId,
        age: 30,
        height: 175,
        weight: 72,
        fitnessExperience: FitnessExperience.beginner,
        activityLevel: ActivityLevel.newToFitness,
        goal: FitnessGoal.improveFitness,
      ),
    );
    final routine = RoutineData(
      'Test routine',
      'Beginner',
      'Dumbbells',
      'Test',
      [RoutineExercise('Goblet squat', '1', '8-10', '60s', '', false)],
      id: 'test-routine',
    );
    store.addRoutine(routine);
    store.addWorkout(
      Workout.fromRoutine(
        id: 'test-workout',
        userId: firstUser.userId,
        routine: routine,
        date: DateTime(2026, 12, 11),
        durationSeconds: 600,
        exercises: const [
          PerformedExercise(
            exerciseId: 'goblet_squat',
            name: 'Goblet squat',
            sets: [WorkoutSet(repetitions: 8, weight: 10)],
          ),
        ],
      ),
    );

    store.signOut();
    store.signInLocally('fittrack-second@example.com');
    expect(store.needsProfileSetup, isTrue);
    expect(store.currentProfile, isNull);
    expect(store.currentUserRoutines, isEmpty);
    expect(store.currentUserWorkouts, isEmpty);

    store.signOut();
    store.signInLocally('fittrack-first@example.com');
    expect(store.needsProfileSetup, isFalse);
    expect(store.currentUserRoutines, hasLength(1));
    expect(store.currentUserWorkouts, hasLength(1));
    store.signOut();
  });

  test(
    'routines can be created, updated and deleted through the store',
    () async {
      final store = FitnessStore.instance;
      store.signOut();
      store.signInLocally('fittrack-routines@example.com');

      final routine = await store.createRoutine(
        RoutineData('Initial routine', 'Beginner', 'Dumbbells', 'A routine', [
          RoutineExercise('Goblet squat', '1', '8-10', '60s', '', false),
        ], id: 'crud-routine'),
      );
      expect(store.currentUserRoutines.single.title, 'Initial routine');

      await store.updateRoutine(
        RoutineData(
          'Updated routine',
          routine.level,
          routine.equipment,
          routine.description,
          routine.exercises,
          id: routine.id,
        ),
      );
      expect(store.currentUserRoutines.single.title, 'Updated routine');

      await store.deleteRoutine(routine.id);
      expect(store.currentUserRoutines, isEmpty);
      store.signOut();
    },
  );
}
