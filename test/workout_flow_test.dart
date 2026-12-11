import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fitness_tracker/fittrack_pages.dart';
import 'package:fitness_tracker/models/routine.dart';
import 'package:fitness_tracker/services/fitness_store.dart';
import 'package:fitness_tracker/workout_pages.dart';

void main() {
  final store = FitnessStore.instance;

  tearDown(() {
    store.signOut();
  });

  testWidgets('a new authenticated user routes to profile setup', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  store.signInLocally('first-login-flow@example.com');
                  openAfterAuthentication(context);
                },
                child: const Text('Simulate login'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Simulate login'));
    await tester.pumpAndSettle();

    expect(find.text('Profile setup'), findsOneWidget);
  });

  testWidgets('a completed workout records its sets for the signed-in user', (
    tester,
  ) async {
    final user = store.signInLocally('workout-flow@example.com');
    final routine = RoutineData(
      'Test routine',
      'Beginner',
      'Dumbbells',
      'A test routine',
      [RoutineExercise('Goblet squat', '1', '8-10', '60s', '', false)],
      id: 'workout-flow-routine',
    );

    await tester.pumpWidget(
      MaterialApp(home: WorkoutSessionPage(routine: routine)),
    );
    await tester.enterText(find.byType(TextField).at(0), '8');
    await tester.enterText(find.byType(TextField).at(1), '12.5');
    await tester.tap(find.text('Finish workout'));
    await tester.pumpAndSettle();

    final workouts = store.currentUserWorkouts;
    expect(workouts, hasLength(1));
    expect(workouts.single.userId, user.userId);
    expect(workouts.single.exercises.single.sets.single.repetitions, 8);
    expect(workouts.single.exercises.single.sets.single.weight, 12.5);
  });
}
