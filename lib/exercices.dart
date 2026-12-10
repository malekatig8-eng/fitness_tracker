import 'package:flutter/material.dart';

import 'app_nav.dart';
import 'exercise_detail.dart';
import 'fittrack_pages.dart';
import 'forma_theme.dart';
import 'routines.dart';
import 'today_pages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await formaTheme.load();
  runApp(const MyApp());
}

// Le défilement s'arrête net, sans étirer l'image ni le texte
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    addExercisesToRoutine = chooseRoutineForExercises;
    formaTheme.addListener(_onTheme);
  }

  void _onTheme() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    formaTheme.removeListener(_onTheme);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scrollBehavior: const AppScrollBehavior(),
      title: 'fitrack',
      theme: FormaThemes.light,
      darkTheme: FormaThemes.dark,
      themeMode: formaTheme.mode,
      themeAnimationStyle: AnimationStyle.noAnimation,
      home: const WelcomePage(),
      routes: {
        '/login': (context) => const LoginPage(),
        '/home': (context) => const HomePage(),
        '/routines': (context) => const RoutinesPage(),
        '/exercises': (context) => const ExercisesPage(),
        '/profile': (context) => ProfilePage(
              onLogout: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LoginPage(),
                  ),
                  (route) => false,
                );
              },
            ),
      },
    );
  }
}

// Une classe simple (cours Chapitre 1, §4.9)
class Exercise {
  String name;
  String muscles;
  String equipment;
  String description;
  bool selected;

  Exercise(
    this.name,
    this.muscles,
    this.equipment,
    this.description,
    this.selected,
  );
}

// Widget réutilisable pour les boutons "Muscle" et "Equipment"
class FilterButton extends StatelessWidget {
  final String label;
  final bool active;

  const FilterButton({super.key, required this.label, this.active = false});

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final background = active ? forma.primary : forma.surface;
    final foreground = active ? Colors.white : forma.text;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: active ? forma.primary : forma.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(color: foreground, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 4),
          Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: foreground),
        ],
      ),
    );
  }
}

class ExercisesPage extends StatefulWidget {
  const ExercisesPage({super.key});

  @override
  State<ExercisesPage> createState() => _ExercisesPageState();
}

class _ExercisesPageState extends State<ExercisesPage> {
  final TextEditingController searchController = TextEditingController();
  String muscleFilter = 'All';
  String equipmentFilter = 'All';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Exercise> exercises = [
    for (final info in exerciseCatalog)
      Exercise(
        info.name,
        info.muscles,
        info.equipment,
        info.description,
        info.name == 'Hip thrust' || info.name == 'Romanian deadlift',
      ),
  ];

  // Compte les exercices sélectionnés
  int countSelected() {
    int n = 0;
    for (var e in exercises) {
      if (e.selected) {
        n++;
      }
    }
    return n;
  }

  // Même principe que increment() du cours §5.4
  void toggle(Exercise exercise) {
    setState(() {
      exercise.selected = !exercise.selected;
    });
  }

  // Les choix du menu, lus dans la liste des exercices
  List<String> choices(bool muscles) {
    List<String> options = ['All'];
    for (var e in exercises) {
      String text = muscles ? e.muscles : e.equipment;
      List<String> parts = text.split(' · ');
      for (var part in parts) {
        if (part == 'Dumbbell') {
          part = 'Dumbbells';
        }
        if (!options.contains(part)) {
          options.add(part);
        }
      }
    }
    return options;
  }

  bool matchesSearch(Exercise e) {
    String query = searchController.text.trim().toLowerCase();
    if (query == '') {
      return true;
    }
    String text = '${e.name} ${e.muscles} ${e.equipment} ${e.description}'.toLowerCase();
    return text.contains(query);
  }

  bool matchesChoice(String value, String filter) {
    if (filter == 'All') {
      return true;
    }
    if (filter == 'Dumbbells') {
      return value.toLowerCase().contains('dumbbell');
    }
    return value.toLowerCase().contains(filter.toLowerCase());
  }

  // Exercices qui passent la recherche et les deux filtres
  List<Exercise> visibleExercises() {
    List<Exercise> result = [];
    for (var e in exercises) {
      if (!matchesSearch(e)) {
        continue;
      }
      if (!matchesChoice(e.muscles, muscleFilter)) {
        continue;
      }
      if (!matchesChoice(e.equipment, equipmentFilter)) {
        continue;
      }
      result.add(e);
    }
    return result;
  }

  Widget buildFilter(
    String title,
    String selected,
    List<String> options,
    void Function(String) onSelected,
  ) {
    String label = selected == 'All' ? title : selected;

    return PopupMenuButton<String>(
      onSelected: (value) {
        setState(() {
          onSelected(value);
        });
      },
      itemBuilder: (context) {
        return options.map((option) {
          return PopupMenuItem<String>(
            value: option,
            child: Text(option),
          );
        }).toList();
      },
      child: FilterButton(label: label, active: selected != 'All'),
    );
  }

  // Une ligne de la liste
  Widget buildItem(Exercise e) {
    final forma = context.forma;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: formaCard(context),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => openExercisePage(context, e.name),
                child: Row(
                  children: [
                    ExerciseImage(
                      name: e.name,
                      width: 84,
                      height: 72,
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
                          const SizedBox(height: 3),
                          Text(e.muscles, style: TextStyle(color: forma.muted, fontSize: 13)),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(Icons.fitness_center, size: 14, color: forma.muted),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  e.equipment,
                                  style: TextStyle(color: forma.muted, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                toggle(e);
              },
              icon: Icon(
                e.selected ? Icons.check_circle : Icons.add_circle_outline,
                color: forma.primary,
                size: 30,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    List<Exercise> shown = visibleExercises();

    return Scaffold(
      backgroundColor: forma.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Exercises',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        color: forma.text,
                      ),
                    ),
                  ),
                  const FormaThemeButton(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {});
                },
                decoration: InputDecoration(
                  hintText: 'Search for an exercise...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: searchController.text == ''
                      ? null
                      : IconButton(
                          onPressed: () {
                            searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close),
                        ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      buildFilter('Muscles', muscleFilter, choices(true), (value) {
                        muscleFilter = value;
                      }),
                      const SizedBox(width: 12),
                      buildFilter(
                        'Equipment',
                        equipmentFilter,
                        choices(false),
                        (value) {
                          equipmentFilter = value;
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: shown.isEmpty
                  ? Center(
                      child: Text(
                        'No exercises found',
                        style: TextStyle(color: forma.muted),
                      ),
                    )
                  : ListView.builder(
                      itemCount: shown.length,
                      itemBuilder: (context, index) {
                        return buildItem(shown[index]);
                      },
                    ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
              decoration: BoxDecoration(
                color: forma.background,
                border: Border(top: BorderSide(color: forma.border)),
              ),
              child: Row(
                children: [
                  Text(
                    '${countSelected()} selected',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: forma.text,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FormaPrimaryButton(
                      label: 'Add to routine',
                      onPressed: () {
                        final names = <String>[];
                        for (final exercise in exercises) {
                          if (exercise.selected) names.add(exercise.name);
                        }
                        chooseRoutineForExercises(context, names);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: FormaBottomNav(
        currentIndex: 2,
        onTap: (index) => openMainTab(context, index, 2),
      ),
    );
  }
}
