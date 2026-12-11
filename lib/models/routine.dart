String exerciseIdForName(String name) => name
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
    .replaceAll(RegExp(r'^_|_$'), '');

class RoutineExercise {
  final String name;
  String sets;
  String reps;
  String rest;
  String weight;
  bool expanded;

  RoutineExercise(
    this.name,
    this.sets,
    this.reps,
    this.rest,
    this.weight,
    this.expanded,
  );

  String get exerciseId => exerciseIdForName(name);
}

class RoutineData {
  final String id;
  String title;
  String level;
  String equipment;
  String description;
  List<RoutineExercise> exercises;

  RoutineData(
    this.title,
    this.level,
    this.equipment,
    this.description,
    this.exercises, {
    String? id,
  }) : id = id ?? 'routine-${exerciseIdForName(title)}';
}
