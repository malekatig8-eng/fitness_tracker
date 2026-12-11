import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'exercise_images.dart';
import 'models/routine.dart';
import 'models/workout.dart';
import 'services/fitness_store.dart';

const Color _plum = Color(0xFF7B2150);
const Color _lightPink = Color(0xFFF7ECF1);

class _SetInput {
  final TextEditingController repetitions = TextEditingController();
  final TextEditingController weight = TextEditingController();
  bool completed = false;

  void dispose() {
    repetitions.dispose();
    weight.dispose();
  }
}

class WorkoutSessionPage extends StatefulWidget {
  final RoutineData routine;

  const WorkoutSessionPage({super.key, required this.routine});

  @override
  State<WorkoutSessionPage> createState() => _WorkoutSessionPageState();
}

class _WorkoutSessionPageState extends State<WorkoutSessionPage> {
  late final List<List<_SetInput>> _setInputs;
  final Stopwatch _stopwatch = Stopwatch();
  int _exerciseIndex = 0;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _setInputs = List.generate(
      widget.routine.exercises.length,
      (index) => List.generate(
        int.tryParse(widget.routine.exercises[index].sets) ?? 1,
        (_) => _SetInput(),
      ),
    );
    _stopwatch.start();
  }

  @override
  void dispose() {
    _stopwatch.stop();
    for (final exerciseSets in _setInputs) {
      for (final set in exerciseSets) {
        set.dispose();
      }
    }
    super.dispose();
  }

  void _addSet() {
    setState(() {
      _setInputs[_exerciseIndex].add(_SetInput());
    });
  }

  void _removeSet(int index) {
    if (_setInputs[_exerciseIndex].length <= 1) {
      return;
    }
    setState(() {
      _setInputs[_exerciseIndex].removeAt(index).dispose();
    });
  }

  double? _parseWeight(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty ||
        trimmed.toLowerCase() == 'bodyweight' ||
        trimmed.toLowerCase() == 'no weight') {
      return 0;
    }

    final weight = double.tryParse(trimmed);
    if (weight == null || !weight.isFinite || weight < 0) {
      return null;
    }
    return weight;
  }

  void _completeSet(_SetInput input) {
    final repetitions = int.tryParse(input.repetitions.text.trim());
    if (repetitions == null || repetitions < 1) {
      _showMessage('Enter the number of reps to complete this set.');
      return;
    }
    if (_parseWeight(input.weight.text) == null) {
      _showMessage('Enter a weight in kg, Bodyweight, or leave it empty.');
      return;
    }
    setState(() => input.completed = true);
  }

  Future<void> _finishWorkout() async {
    if (_isSaving) {
      return;
    }
    final userId = FitnessStore.instance.currentUser?.userId;
    if (userId == null) {
      _showMessage('Please log in before saving a workout.');
      return;
    }

    final performedExercises = <PerformedExercise>[];
    for (
      var exerciseIndex = 0;
      exerciseIndex < widget.routine.exercises.length;
      exerciseIndex++
    ) {
      final routineExercise = widget.routine.exercises[exerciseIndex];
      final recordedSets = <WorkoutSet>[];
      for (
        var setIndex = 0;
        setIndex < _setInputs[exerciseIndex].length;
        setIndex++
      ) {
        final setInput = _setInputs[exerciseIndex][setIndex];
        final repetitions = int.tryParse(setInput.repetitions.text.trim());
        final weight = _parseWeight(setInput.weight.text);
        if (repetitions == null ||
            repetitions < 1 ||
            weight == null ||
            !weight.isFinite) {
          _showMessage(
            'Enter valid reps and use a numeric weight or Bodyweight.',
          );
          setState(() => _exerciseIndex = exerciseIndex);
          return;
        }
        recordedSets.add(WorkoutSet(repetitions: repetitions, weight: weight));
      }
      performedExercises.add(
        PerformedExercise(
          exerciseId: routineExercise.exerciseId,
          name: routineExercise.name,
          sets: recordedSets,
        ),
      );
    }

    final workout = Workout.fromRoutine(
      id: FitnessStore.instance.createId('workout'),
      userId: userId,
      routine: widget.routine,
      date: DateTime.now(),
      durationSeconds: _stopwatch.elapsed.inSeconds,
      exercises: performedExercises,
    );
    setState(() => _isSaving = true);
    try {
      await FitnessStore.instance.saveWorkout(workout);
    } on FirebaseException catch (error) {
      if (mounted) {
        _showMessage(error.message ?? 'Could not save this workout.');
      }
      return;
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }

    _stopwatch.stop();
    if (!mounted) {
      return;
    }
    Navigator.pop(context, true);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    if (widget.routine.exercises.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Workout')),
        body: const Center(child: Text('This routine has no exercises.')),
      );
    }

    final exercise = widget.routine.exercises[_exerciseIndex];
    final progress = (_exerciseIndex + 1) / widget.routine.exercises.length;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _plum,
        title: const Text('Workout'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.routine.title,
                  style: const TextStyle(
                    color: _plum,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  color: _plum,
                  backgroundColor: _lightPink,
                ),
                const SizedBox(height: 6),
                Text(
                  'Exercise ${_exerciseIndex + 1} of ${widget.routine.exercises.length}',
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    imageForExercise(exercise.name),
                    height: 190,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  exercise.name,
                  style: const TextStyle(
                    color: _plum,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Suggested range: ${exercise.reps.replaceAll('-', '–')} reps. '
                  'Choose a comfortable number.',
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _lightPink,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'New to this exercise? Start comfortably and focus on learning the movement.',
                    style: TextStyle(color: _plum),
                  ),
                ),
                const SizedBox(height: 16),
                for (
                  var index = 0;
                  index < _setInputs[_exerciseIndex].length;
                  index++
                )
                  _buildSetRow(index, _setInputs[_exerciseIndex][index]),
                TextButton.icon(
                  onPressed: _addSet,
                  icon: const Icon(Icons.add),
                  label: const Text('Add set'),
                  style: TextButton.styleFrom(foregroundColor: _plum),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  OutlinedButton(
                    onPressed: _exerciseIndex == 0
                        ? null
                        : () => setState(() => _exerciseIndex--),
                    child: const Text('Previous'),
                  ),
                  const SizedBox(width: 8),
                  if (_exerciseIndex < widget.routine.exercises.length - 1)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => setState(() => _exerciseIndex++),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _plum,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Next exercise'),
                      ),
                    )
                  else
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _finishWorkout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _plum,
                          foregroundColor: Colors.white,
                        ),
                        child: _isSaving
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text('Finish workout'),
                      ),
                    ),
                  if (_exerciseIndex < widget.routine.exercises.length - 1)
                    TextButton(
                      onPressed: _isSaving ? null : _finishWorkout,
                      child: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Finish'),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetRow(int index, _SetInput input) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _lightPink,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: input.completed ? _plum : Colors.transparent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Set ${index + 1}',
                  style: const TextStyle(
                    color: _plum,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (input.completed) ...[
                const Icon(Icons.check_circle, color: _plum, size: 18),
                const SizedBox(width: 4),
                const Text(
                  'Completed',
                  style: TextStyle(color: _plum, fontWeight: FontWeight.w600),
                ),
              ],
              IconButton(
                tooltip: 'Remove set',
                onPressed: _setInputs[_exerciseIndex].length <= 1
                    ? null
                    : () => _removeSet(index),
                icon: const Icon(Icons.remove_circle_outline),
                color: _plum,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: input.repetitions,
                  keyboardType: TextInputType.number,
                  onChanged: (_) {
                    if (input.completed) {
                      setState(() => input.completed = false);
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Reps',
                    hintText: widget.routine.exercises[_exerciseIndex].reps
                        .replaceAll('-', '–'),
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: input.weight,
                  keyboardType: TextInputType.text,
                  onChanged: (_) {
                    if (input.completed) {
                      setState(() => input.completed = false);
                    }
                  },
                  decoration: const InputDecoration(
                    labelText: 'Weight (kg)',
                    hintText: 'Optional or Bodyweight',
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: input.completed ? null : () => _completeSet(input),
              style: OutlinedButton.styleFrom(
                foregroundColor: _plum,
                side: const BorderSide(color: _plum),
              ),
              child: Text(input.completed ? 'Set completed' : 'Complete set'),
            ),
          ),
        ],
      ),
    );
  }
}

class WorkoutHistoryPage extends StatelessWidget {
  const WorkoutHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final workouts = FitnessStore.instance.currentUserWorkouts;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _plum,
        title: const Text('Workout History'),
      ),
      body: workouts.isEmpty
          ? const Center(child: Text('No completed workouts yet.'))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: workouts.length,
              itemBuilder: (context, index) {
                final workout = workouts[index];
                return Card(
                  color: _lightPink,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: ListTile(
                    title: Text(
                      workout.routineName,
                      style: const TextStyle(
                        color: _plum,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      '${_formatDuration(workout.durationSeconds)} · '
                      '${workout.exercises.length} exercises · '
                      '${MaterialLocalizations.of(context).formatMediumDate(workout.date)}',
                    ),
                    trailing: const Icon(Icons.chevron_right, color: _plum),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (context) =>
                              WorkoutDetailPage(workout: workout),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

class WorkoutDetailPage extends StatelessWidget {
  final Workout workout;

  const WorkoutDetailPage({super.key, required this.workout});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _plum,
        title: Text(workout.routineName),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            MaterialLocalizations.of(context).formatMediumDate(workout.date),
            style: const TextStyle(color: _plum, fontSize: 18),
          ),
          const SizedBox(height: 4),
          Text('Duration: ${_formatDuration(workout.durationSeconds)}'),
          const SizedBox(height: 20),
          Text(
            '${workout.exercises.length} exercises',
            style: const TextStyle(
              color: _plum,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          for (final exercise in workout.exercises)
            Card(
              color: _lightPink,
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: const TextStyle(
                        color: _plum,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (var index = 0; index < exercise.sets.length; index++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          'Set ${index + 1}: '
                          '${exercise.sets[index].repetitions} reps · '
                          '${exercise.sets[index].weight} kg',
                        ),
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

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    final workouts = FitnessStore.instance.currentUserWorkouts;
    final totalSeconds = workouts.fold<int>(
      0,
      (total, workout) => total + workout.durationSeconds,
    );
    final totalMinutes = totalSeconds ~/ 60;
    final totalExercises = workouts.fold<int>(
      0,
      (total, workout) => total + workout.exercises.length,
    );
    final weeklyMinutes = _minutesForLastSevenDays(workouts);
    final hasEnoughHistory = workouts.length >= 2;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _plum,
        title: const Text('Progress'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(
                child: _statCard(
                  'Workouts',
                  '${workouts.length}',
                  Icons.fitness_center,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _statCard(
                  'Minutes',
                  '$totalMinutes',
                  Icons.timer_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _statCard(
                  'Exercises',
                  '$totalExercises',
                  Icons.list_alt,
                ),
              ),
            ],
          ),
          if (hasEnoughHistory) ...[
            const SizedBox(height: 24),
            const Text(
              'Workout minutes · last 7 days',
              style: TextStyle(
                color: _plum,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _weeklyChart(weeklyMinutes),
          ],
          const SizedBox(height: 24),
          const Text(
            'Recent workouts',
            style: TextStyle(
              color: _plum,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          if (workouts.isEmpty)
            const Text('Complete a workout to start tracking progress.')
          else
            for (final workout in workouts.take(5))
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(workout.routineName),
                subtitle: Text(
                  '${_formatDuration(workout.durationSeconds)} · '
                  '${MaterialLocalizations.of(context).formatMediumDate(workout.date)}',
                ),
              ),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _lightPink,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, color: _plum),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: _plum,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _weeklyChart(List<int> minutes) {
    final maxMinutes = minutes.fold<int>(
      1,
      (maximum, value) => value > maximum ? value : maximum,
    );
    final today = DateTime.now();
    const weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(7, (index) {
          final day = today.subtract(Duration(days: 6 - index));
          final weekday = weekdays[day.weekday - 1];
          final fraction = minutes[index] / maxMinutes;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${minutes[index]}',
                    style: const TextStyle(fontSize: 11),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 90 * fraction + 4,
                    decoration: BoxDecoration(
                      color: _plum,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(weekday, style: const TextStyle(fontSize: 11)),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

List<int> _minutesForLastSevenDays(List<Workout> workouts) {
  final today = DateTime.now();
  final dates = List.generate(7, (index) {
    final date = today.subtract(Duration(days: 6 - index));
    return DateTime(date.year, date.month, date.day);
  });
  return dates.map((date) {
    final seconds = workouts
        .where(
          (workout) =>
              workout.date.year == date.year &&
              workout.date.month == date.month &&
              workout.date.day == date.day,
        )
        .fold<int>(0, (total, workout) => total + workout.durationSeconds);
    return seconds ~/ 60;
  }).toList();
}

String _formatDuration(int seconds) {
  final duration = Duration(seconds: seconds);
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  if (hours > 0) {
    return '$hours hr $minutes min';
  }
  return '$minutes min';
}
