import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'build_a_routine.dart';
import 'exercise_images.dart';
import 'fittrack_pages.dart';
import 'models/routine.dart';
import 'services/fitness_store.dart';
import 'workout_pages.dart';

// ---------------------------------------------------------
// Couleurs utilisees partout (on les ecrit une seule fois)
// ---------------------------------------------------------
const Color mainColor = Color(0xFF9B3D5E); // bordeaux
const Color lightColor = Color(0xFFF6E7ED); // rose clair

// ---------------------------------------------------------
// PAGE PRINCIPALE (StatefulWidget car les onglets changent)
// ---------------------------------------------------------
class RoutinesPage extends StatefulWidget {
  const RoutinesPage({super.key});

  @override
  State<RoutinesPage> createState() => _RoutinesPageState();
}

class _RoutinesPageState extends State<RoutinesPage> {
  int selectedTab = 1; // 0 = My routines, 1 = Discover
  int selectedMenu = 1; // 0 = Today, 1 = Routines, 2 = Exercises
  late Future<List<RoutineData>> savedRoutinesFuture;

  // Les routines proposees, chacune avec ses exercices
  List<RoutineData> routines = [
    RoutineData(
      "Full body foundations",
      "Beginner · 40 min",
      "Dumbbells · Bench",
      "A balanced, beginner-friendly strength routine.",
      [
        RoutineExercise("Goblet squat", "3", "10-12", "90s", "", false),
        RoutineExercise("Romanian deadlift", "3", "8-10", "90s", "", false),
        RoutineExercise("Shoulder press", "3", "8-10", "60s", "", false),
        RoutineExercise("Lat pulldown", "3", "10-12", "60s", "", false),
      ],
    ),
    RoutineData(
      "Lower body focus",
      "Intermediate · 45 min",
      "Dumbbells · Barbell · Bench",
      "Build lower-body strength with targeted, compound lifts.",
      [
        RoutineExercise("Hip thrust", "4", "10-12", "90s", "20", false),
        RoutineExercise("Romanian deadlift", "3", "8-10", "90s", "", false),
        RoutineExercise("Bulgarian split squat", "3", "8-10", "90s", "", false),
        RoutineExercise("Goblet squat", "3", "10-12", "90s", "", false),
        RoutineExercise("Calf raise", "3", "12-15", "60s", "", false),
      ],
    ),
    RoutineData(
      "Upper body strength",
      "Intermediate · 40 min",
      "Dumbbells · Cable machine",
      "Build strength and definition in your upper body.",
      [
        RoutineExercise("Lat pulldown", "4", "8-10", "90s", "", false),
        RoutineExercise("Shoulder press", "4", "6-8", "90s", "", false),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    savedRoutinesFuture = FitnessStore.instance.loadRoutines();
  }

  Future<void> _openRoutineEditor({RoutineData? routine}) async {
    final result = await Navigator.push<RoutineData>(
      context,
      MaterialPageRoute(
        builder: (context) => BuildRoutinePage(routine: routine),
      ),
    );
    if (result == null || !mounted) {
      return;
    }

    try {
      if (routine == null) {
        await FitnessStore.instance.createRoutine(result);
      } else {
        await FitnessStore.instance.updateRoutine(result);
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        _showError(error);
      }
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      savedRoutinesFuture = FitnessStore.instance.loadRoutines();
      selectedTab = 0;
    });
  }

  Future<void> _confirmDeleteRoutine(RoutineData routine) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete routine?'),
        content: Text('Delete "${routine.title}" from My routines?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) {
      return;
    }

    try {
      await FitnessStore.instance.deleteRoutine(routine.id);
    } on FirebaseException catch (error) {
      if (mounted) {
        _showError(error);
      }
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      savedRoutinesFuture = FitnessStore.instance.loadRoutines();
    });
  }

  Widget _buildSavedRoutines() {
    return FutureBuilder<List<RoutineData>>(
      future: savedRoutinesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load routines.'),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.black54),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        savedRoutinesFuture = FitnessStore.instance
                            .loadRoutines();
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final savedRoutines = snapshot.data ?? const <RoutineData>[];
        if (savedRoutines.isEmpty) {
          return const Center(child: Text("Aucune routine pour le moment"));
        }
        return ListView.builder(
          itemCount: savedRoutines.length,
          itemBuilder: (context, index) {
            final routine = savedRoutines[index];
            return RoutineCard(
              routine: routine,
              isSaved: true,
              onEdit: () => _openRoutineEditor(routine: routine),
              onDelete: () => _confirmDeleteRoutine(routine),
            );
          },
        );
      },
    );
  }

  void _showError(FirebaseException error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.message ?? 'Could not save this routine.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          "Routines",
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: mainColor,
          ),
        ),
      ),
      body: Column(
        children: [
          // 1) Les deux onglets
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: lightColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(child: buildTab("My routines", 0)),
                  Expanded(child: buildTab("Discover", 1)),
                ],
              ),
            ),
          ),

          // 2) La liste (Expanded obligatoire dans une Column)
          Expanded(
            child: selectedTab == 1
                ? ListView.builder(
                    itemCount: routines.length,
                    itemBuilder: (context, index) {
                      return RoutineCard(routine: routines[index]);
                    },
                  )
                : _buildSavedRoutines(),
          ),

          // 3) Le bouton "Create a routine"
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () => _openRoutineEditor(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: lightColor,
                  foregroundColor: mainColor,
                  elevation: 0,
                ),
                icon: const Icon(Icons.add),
                label: const Text(
                  "Create a routine",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ),
        ],
      ),

      // 4) La barre de navigation en bas
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedMenu,
        selectedItemColor: mainColor,
        unselectedItemColor: Colors.black87,
        onTap: (index) {
          if (index == 0) {
            openAppPage(context, '/home');
            return;
          }
          if (index == 2) {
            openAppPage(context, '/exercises');
            return;
          }
          setState(() {
            selectedMenu = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: "Today",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.layers), label: "Routines"),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: "Exercises",
          ),
        ],
      ),
    );
  }

  // Un onglet : GestureDetector > Container > Text
  Widget buildTab(String text, int number) {
    bool isSelected = selectedTab == number;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTab = number;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? mainColor : lightColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: isSelected ? Colors.white : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// WIDGET REUTILISABLE : une carte de routine (StatelessWidget)
// ---------------------------------------------------------
class RoutineCard extends StatelessWidget {
  final RoutineData routine;
  final bool isSaved;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const RoutineCard({
    super.key,
    required this.routine,
    this.isSaved = false,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // A gauche : l'image (un Container avec une icone)
          Container(
            width: 100,
            height: 120,
            decoration: BoxDecoration(
              color: lightColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.fitness_center, size: 40, color: mainColor),
          ),
          const SizedBox(width: 12),

          // A droite : les textes + le bouton
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  routine.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(routine.level),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.fitness_center, size: 14),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  routine.equipment,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                RoutineDetailPage(routine: routine),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: mainColor,
                      ),
                      child: const Text("Use routine"),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(routine.description, style: const TextStyle(fontSize: 13)),
                if (isSaved)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit'),
                        style: TextButton.styleFrom(foregroundColor: mainColor),
                      ),
                      TextButton.icon(
                        onPressed: onDelete,
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Delete'),
                        style: TextButton.styleFrom(foregroundColor: mainColor),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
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
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: mainColor,
        title: Text(
          routine.title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: mainColor,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(routine.level, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 8),
          Text(routine.description, style: const TextStyle(fontSize: 15)),
          const SizedBox(height: 20),
          Text(
            "${routine.exercises.length} exercises",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          for (var e in routine.exercises) buildExercise(e),
          const SizedBox(height: 20),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => WorkoutSessionPage(routine: routine),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: mainColor,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start Workout'),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildExercise(RoutineExercise e) {
    String details = "${e.sets} sets × ${e.reps} reps · Rest ${e.rest}";
    if (e.weight != "") {
      details = "$details · ${e.weight} kg";
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              imageForExercise(e.name),
              width: 100,
              height: 76,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(details),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
