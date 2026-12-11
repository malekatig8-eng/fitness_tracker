import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/routine.dart';
import '../models/user_profile.dart';
import '../models/workout.dart';
import 'firestore_service.dart';

class FitnessUser {
  final String userId;
  final String email;
  final String displayName;

  const FitnessUser({
    required this.userId,
    required this.email,
    required this.displayName,
  });
}

class FitnessStore extends ChangeNotifier {
  FitnessStore._();

  static final FitnessStore instance = FitnessStore._();

  final Map<String, FitnessUser> _usersByEmail = {};
  final Map<String, UserProfile> _profilesByUserId = {};
  final Map<String, List<RoutineData>> _routinesByUserId = {};
  final Map<String, List<Workout>> _workoutsByUserId = {};
  FitnessUser? _currentUser;
  bool _firebaseSession = false;
  int _idCounter = 0;

  FitnessUser? get currentUser => _currentUser;

  UserProfile? get currentProfile {
    final userId = _currentUser?.userId;
    return userId == null ? null : _profilesByUserId[userId];
  }

  bool get needsProfileSetup => currentProfile?.profileCompleted != true;

  List<RoutineData> get currentUserRoutines {
    final userId = _currentUser?.userId;
    if (userId == null) {
      return const [];
    }
    return List.unmodifiable(_routinesByUserId[userId] ?? const []);
  }

  List<Workout> get currentUserWorkouts {
    final userId = _currentUser?.userId;
    if (userId == null) {
      return const [];
    }
    final workouts = List<Workout>.of(_workoutsByUserId[userId] ?? const []);
    workouts.sort((a, b) => b.date.compareTo(a.date));
    return List.unmodifiable(workouts);
  }

  int get currentUserWorkoutMinutes =>
      currentUserWorkouts.fold<int>(
        0,
        (totalSeconds, workout) => totalSeconds + workout.durationSeconds,
      ) ~/
      60;

  Future<void> connectFirebaseUser(User user, {String? displayName}) async {
    final userId = user.uid;
    final name =
        displayName ??
        (user.displayName?.trim().isNotEmpty == true
            ? user.displayName!.trim()
            : user.email?.split('@').first ?? 'FitTrack user');
    _currentUser = FitnessUser(
      userId: userId,
      email: user.email ?? '',
      displayName: name,
    );
    _firebaseSession = true;
    notifyListeners();

    final firestore = FirestoreService.instance;
    await firestore.ensureUserDocument(
      email: user.email ?? '',
      displayName: name,
    );
    final profile = await firestore.getProfile();
    final routines = await firestore.getRoutines();
    final workouts = await firestore.getWorkouts();

    if (_currentUser?.userId != userId || !_firebaseSession) {
      return;
    }
    if (profile == null) {
      _profilesByUserId.remove(userId);
    } else {
      _profilesByUserId[userId] = profile;
    }
    _routinesByUserId[userId] = routines;
    _workoutsByUserId[userId] = workouts;
    notifyListeners();
  }

  FitnessUser signInLocally(String email) {
    return _activateUser(email, email.split('@').first);
  }

  FitnessUser signUpLocally(String email, String displayName) {
    return _activateUser(email, displayName.trim());
  }

  FitnessUser _activateUser(String email, String displayName) {
    _firebaseSession = false;
    final normalizedEmail = email.trim().toLowerCase();
    final existing = _usersByEmail[normalizedEmail];
    if (existing != null) {
      _currentUser = existing;
      notifyListeners();
      return existing;
    }

    final user = FitnessUser(
      userId: createId('user'),
      email: normalizedEmail,
      displayName: displayName,
    );
    _usersByEmail[normalizedEmail] = user;
    _currentUser = user;
    notifyListeners();
    return user;
  }

  void signOut() {
    _currentUser = null;
    _firebaseSession = false;
    notifyListeners();
  }

  String createId(String prefix) {
    _idCounter++;
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
  }

  void saveProfile(UserProfile profile) {
    final currentUserId = _currentUser?.userId;
    if (currentUserId == null || profile.userId != currentUserId) {
      throw StateError('A profile can only be saved for the signed-in user.');
    }
    _profilesByUserId[currentUserId] = profile;
    notifyListeners();
  }

  Future<void> saveProfileForCurrentUser(UserProfile profile) async {
    final currentUserId = _currentUser?.userId;
    if (currentUserId == null || profile.userId != currentUserId) {
      throw StateError('A profile can only be saved for the signed-in user.');
    }
    if (_firebaseSession) {
      await FirestoreService.instance.saveProfile(profile);
    }
    _profilesByUserId[currentUserId] = profile;
    notifyListeners();
  }

  Future<List<RoutineData>> loadRoutines() async {
    final userId = _currentUser?.userId;
    if (userId == null) {
      return const [];
    }
    if (!_firebaseSession) {
      return currentUserRoutines;
    }

    final routines = await FirestoreService.instance.getRoutines();
    if (_currentUser?.userId != userId || !_firebaseSession) {
      return const [];
    }
    _routinesByUserId[userId] = routines;
    notifyListeners();
    return currentUserRoutines;
  }

  Future<RoutineData> createRoutine(RoutineData routine) async {
    final userId = _currentUser?.userId;
    if (userId == null) {
      throw StateError('A user must be signed in to save a routine.');
    }
    final savedRoutine = _firebaseSession
        ? await FirestoreService.instance.createRoutine(routine)
        : routine;
    if (_currentUser?.userId == userId) {
      _routinesByUserId.putIfAbsent(userId, () => []).insert(0, savedRoutine);
      notifyListeners();
    }
    return savedRoutine;
  }

  Future<void> updateRoutine(RoutineData routine) async {
    final userId = _currentUser?.userId;
    if (userId == null) {
      throw StateError('A user must be signed in to update a routine.');
    }
    if (_firebaseSession) {
      await FirestoreService.instance.updateRoutine(routine);
    }
    if (_currentUser?.userId == userId) {
      final routines = _routinesByUserId.putIfAbsent(userId, () => []);
      final index = routines.indexWhere((saved) => saved.id == routine.id);
      if (index >= 0) {
        routines[index] = routine;
      } else {
        routines.insert(0, routine);
      }
      notifyListeners();
    }
  }

  Future<void> deleteRoutine(String routineId) async {
    final userId = _currentUser?.userId;
    if (userId == null) {
      throw StateError('A user must be signed in to delete a routine.');
    }
    if (_firebaseSession) {
      await FirestoreService.instance.deleteRoutine(routineId);
    }
    _routinesByUserId[userId]?.removeWhere(
      (routine) => routine.id == routineId,
    );
    notifyListeners();
  }

  Future<void> saveWorkout(Workout workout) async {
    final userId = _currentUser?.userId;
    if (userId == null || workout.userId != userId) {
      throw StateError('A workout can only be saved for the signed-in user.');
    }
    if (_firebaseSession) {
      await FirestoreService.instance.saveWorkout(workout);
    }
    addWorkout(workout);
  }

  void addRoutine(RoutineData routine) {
    final userId = _currentUser?.userId;
    if (userId == null) {
      throw StateError('A user must be signed in to save a routine.');
    }
    _routinesByUserId.putIfAbsent(userId, () => []).insert(0, routine);
    notifyListeners();
  }

  void addWorkout(Workout workout) {
    final userId = _currentUser?.userId;
    if (userId == null || workout.userId != userId) {
      throw StateError('A workout can only be saved for the signed-in user.');
    }
    _workoutsByUserId.putIfAbsent(userId, () => []).add(workout);
    notifyListeners();
  }
}
