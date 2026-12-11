import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/routine.dart';
import '../models/user_profile.dart';
import '../models/workout.dart';

class FirestoreService {
  FirestoreService._();

  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      throw StateError(
        'A Firebase user must be signed in to access Firestore.',
      );
    }
    return userId;
  }

  DocumentReference<Map<String, dynamic>> get _userDocument =>
      _firestore.collection('users').doc(_userId);

  CollectionReference<Map<String, dynamic>> get _routines =>
      _userDocument.collection('routines');

  CollectionReference<Map<String, dynamic>> get _workouts =>
      _userDocument.collection('workouts');

  Future<void> ensureUserDocument({
    required String email,
    required String displayName,
  }) {
    return _userDocument.set({
      'email': email,
      'displayName': displayName,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<UserProfile?> getProfile() async {
    final snapshot = await _userDocument.get();
    final rawProfile = snapshot.data()?['profile'];
    if (rawProfile == null) {
      return null;
    }
    if (rawProfile is! Map) {
      throw const FormatException('The saved profile has an invalid format.');
    }
    return _profileFromMap(
      Map<String, dynamic>.from(rawProfile),
      userId: _userId,
    );
  }

  Future<void> saveProfile(UserProfile profile) {
    if (profile.userId != _userId) {
      throw StateError(
        'A profile can only be saved for its authenticated user.',
      );
    }
    return _userDocument.set({
      'profile': _profileToMap(profile),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<List<RoutineData>> getRoutines() async {
    final snapshot = await _routines.orderBy('title').get();
    return snapshot.docs.map(_routineFromDocument).toList();
  }

  Future<RoutineData> createRoutine(RoutineData routine) async {
    final document = _routines.doc();
    await document.set({
      ..._routineToMap(routine),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return _copyRoutine(routine, id: document.id);
  }

  Future<void> updateRoutine(RoutineData routine) {
    return _routines.doc(routine.id).update({
      ..._routineToMap(routine),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteRoutine(String routineId) {
    return _routines.doc(routineId).delete();
  }

  Future<List<Workout>> getWorkouts() async {
    final snapshot = await _workouts.orderBy('date', descending: true).get();
    return snapshot.docs.map(_workoutFromDocument).toList();
  }

  Future<void> saveWorkout(Workout workout) {
    if (workout.userId != _userId) {
      throw StateError(
        'A workout can only be saved for its authenticated user.',
      );
    }
    return _workouts.doc(workout.id).set(_workoutToMap(workout));
  }

  Map<String, dynamic> _profileToMap(UserProfile profile) => {
    'age': profile.age,
    'height': profile.height,
    'weight': profile.weight,
    'fitnessExperience': profile.fitnessExperience.name,
    'activityLevel': profile.activityLevel.name,
    'goal': profile.goal.name,
    'profileCompleted': profile.profileCompleted,
  };

  UserProfile _profileFromMap(
    Map<String, dynamic> map, {
    required String userId,
  }) {
    return UserProfile(
      userId: userId,
      age: _requiredInt(map, 'age'),
      height: _requiredDouble(map, 'height'),
      weight: _requiredDouble(map, 'weight'),
      fitnessExperience: FitnessExperience.values.byName(
        _requiredString(map, 'fitnessExperience'),
      ),
      activityLevel: ActivityLevel.values.byName(
        _requiredString(map, 'activityLevel'),
      ),
      goal: FitnessGoal.values.byName(_requiredString(map, 'goal')),
      profileCompleted: map['profileCompleted'] as bool,
    );
  }

  Map<String, dynamic> _routineToMap(RoutineData routine) => {
    'title': routine.title,
    'level': routine.level,
    'equipment': routine.equipment,
    'description': routine.description,
    'exercises': routine.exercises
        .map(
          (exercise) => {
            'name': exercise.name,
            'sets': exercise.sets,
            'reps': exercise.reps,
            'rest': exercise.rest,
            'weight': exercise.weight,
          },
        )
        .toList(),
  };

  RoutineData _routineFromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final map = document.data();
    final rawExercises = map['exercises'];
    if (rawExercises is! List) {
      throw FormatException('Routine ${document.id} has invalid exercises.');
    }
    final exercises = rawExercises.map((rawExercise) {
      if (rawExercise is! Map) {
        throw FormatException(
          'Routine ${document.id} has an invalid exercise.',
        );
      }
      final exercise = Map<String, dynamic>.from(rawExercise);
      return RoutineExercise(
        _requiredString(exercise, 'name'),
        _requiredString(exercise, 'sets'),
        _requiredString(exercise, 'reps'),
        _requiredString(exercise, 'rest'),
        _requiredString(exercise, 'weight'),
        false,
      );
    }).toList();

    return RoutineData(
      _requiredString(map, 'title'),
      _requiredString(map, 'level'),
      _requiredString(map, 'equipment'),
      _requiredString(map, 'description'),
      exercises,
      id: document.id,
    );
  }

  Map<String, dynamic> _workoutToMap(Workout workout) => {
    'userId': workout.userId,
    'routineId': workout.routineId,
    'routineName': workout.routineName,
    'date': Timestamp.fromDate(workout.date),
    'durationSeconds': workout.durationSeconds,
    'exercises': workout.exercises
        .map(
          (exercise) => {
            'exerciseId': exercise.exerciseId,
            'name': exercise.name,
            'sets': exercise.sets
                .map(
                  (set) => {
                    'repetitions': set.repetitions,
                    'weight': set.weight,
                  },
                )
                .toList(),
          },
        )
        .toList(),
  };

  Workout _workoutFromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final map = document.data();
    final rawExercises = map['exercises'];
    if (rawExercises is! List) {
      throw FormatException('Workout ${document.id} has invalid exercises.');
    }
    final exercises = rawExercises.map((rawExercise) {
      if (rawExercise is! Map) {
        throw FormatException(
          'Workout ${document.id} has an invalid exercise.',
        );
      }
      final exercise = Map<String, dynamic>.from(rawExercise);
      final rawSets = exercise['sets'];
      if (rawSets is! List) {
        throw FormatException('Workout ${document.id} has invalid sets.');
      }
      final sets = rawSets.map((rawSet) {
        if (rawSet is! Map) {
          throw FormatException('Workout ${document.id} has an invalid set.');
        }
        final set = Map<String, dynamic>.from(rawSet);
        return WorkoutSet(
          repetitions: _requiredInt(set, 'repetitions'),
          weight: _requiredDouble(set, 'weight'),
        );
      }).toList();
      return PerformedExercise(
        exerciseId: _requiredString(exercise, 'exerciseId'),
        name: _requiredString(exercise, 'name'),
        sets: sets,
      );
    }).toList();

    return Workout(
      id: document.id,
      userId: _requiredString(map, 'userId'),
      routineId: map['routineId'] as String?,
      routineName: _requiredString(map, 'routineName'),
      date: (map['date'] as Timestamp).toDate(),
      durationSeconds: _requiredInt(map, 'durationSeconds'),
      exercises: exercises,
    );
  }

  RoutineData _copyRoutine(RoutineData routine, {required String id}) {
    return RoutineData(
      routine.title,
      routine.level,
      routine.equipment,
      routine.description,
      routine.exercises
          .map(
            (exercise) => RoutineExercise(
              exercise.name,
              exercise.sets,
              exercise.reps,
              exercise.rest,
              exercise.weight,
              false,
            ),
          )
          .toList(),
      id: id,
    );
  }

  String _requiredString(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! String) {
      throw FormatException('Expected "$key" to be a string.');
    }
    return value;
  }

  int _requiredInt(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! num) {
      throw FormatException('Expected "$key" to be a number.');
    }
    return value.toInt();
  }

  double _requiredDouble(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! num) {
      throw FormatException('Expected "$key" to be a number.');
    }
    return value.toDouble();
  }
}
