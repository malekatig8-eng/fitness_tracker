import 'package:flutter/material.dart';

import 'exercise_detail.dart';
import 'forma_theme.dart';

// Une classe simple (cours Chapitre 1, §4.9)
class Exercise {
  String name;
  String sets;
  String reps;
  String rest;
  String weight;
  bool expanded; // true = la zone de détails est ouverte

  Exercise(this.name, this.sets, this.reps, this.rest, this.weight, this.expanded);
}

// Une routine complete, avec la liste de ses exercices
class RoutineData {
  String title;
  String level;
  String equipment;
  String description;
  List<Exercise> exercises;

  RoutineData(
    this.title,
    this.level,
    this.equipment,
    this.description,
    this.exercises,
  );
}

class BuildRoutinePage extends StatefulWidget {
  const BuildRoutinePage({super.key});

  @override
  State<BuildRoutinePage> createState() => _BuildRoutinePageState();
}

class _BuildRoutinePageState extends State<BuildRoutinePage> {
  // Choix proposés dans les listes déroulantes
  List<String> setsOptions = ['1', '2', '3', '4', '5'];
  List<String> repsOptions = ['6-8', '8-10', '10-12', '12-15'];
  List<String> restOptions = ['30s', '60s', '90s', '120s'];

  // Tous les exercices proposés. Rien n'est choisi au départ.
  List<Exercise> exercises = [
    for (final info in exerciseCatalog)
      Exercise(info.name, '3', '10-12', '90s', '', false),
  ];
  List<bool> selected = List.filled(exerciseCatalog.length, false);

  int get selectedCount {
    int count = 0;
    for (final on in selected) {
      if (on) count++;
    }
    return count;
  }

  // Afficher un message en bas de l'écran (cours §3.5)
  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  // Ouvrir / fermer les détails d'un exercice
  void toggle(int index) {
    setState(() {
      exercises[index].expanded = !exercises[index].expanded;
    });
  }

  // Choisir ou retirer un exercice de la routine
  void toggleSelected(int index) {
    setState(() {
      selected[index] = !selected[index];
    });
  }

  // Demander le nom de la routine avant de l'enregistrer
  Future<String?> askRoutineName() {
    return showDialog<String>(
      context: context,
      builder: (context) => const RoutineNameDialog(confirmLabel: 'Save'),
    );
  }

  // Liste déroulante réutilisable (Sets, Rep range, Rest)
  Widget buildDropdown(
    List<String> options,
    String value,
    void Function(String?) onChanged,
  ) {
    final forma = context.forma;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: forma.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: forma.border),
      ),
      child: DropdownButton<String>(
        value: value,
        dropdownColor: forma.surface,
        style: TextStyle(color: forma.text, fontSize: 14),
        iconEnabledColor: forma.muted,
        underline: const SizedBox(),
        onChanged: onChanged,
        items: options
            .map((o) => DropdownMenuItem<String>(value: o, child: Text(o)))
            .toList(),
      ),
    );
  }

  // Zone de détails (Sets, Rep range, Weight, Rest)
  Widget buildDetails(Exercise e) {
    final forma = context.forma;
    TextStyle labelStyle = TextStyle(
      fontWeight: FontWeight.w700,
      color: forma.text,
      fontSize: 13,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: forma.chip,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 12,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sets', style: labelStyle),
              const SizedBox(height: 4),
              buildDropdown(setsOptions, e.sets, (value) {
                setState(() {
                  e.sets = value!;
                });
              }),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Rep range', style: labelStyle),
              const SizedBox(height: 4),
              buildDropdown(repsOptions, e.reps, (value) {
                setState(() {
                  e.reps = value!;
                });
              }),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Weight (optional)', style: labelStyle),
              const SizedBox(height: 4),
              Row(
                children: [
                  SizedBox(
                    width: 76,
                    child: TextFormField(
                      initialValue: e.weight,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: forma.text),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: forma.surface,
                      ),
                      onChanged: (value) {
                        e.weight = value;
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'kg per dumbbell',
                    style: TextStyle(fontSize: 11, color: forma.muted),
                  ),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Rest', style: labelStyle),
              const SizedBox(height: 4),
              buildDropdown(restOptions, e.rest, (value) {
                setState(() {
                  e.rest = value!;
                });
              }),
            ],
          ),
        ],
      ),
    );
  }

  // Une ligne de la liste (+ ses détails si elle est ouverte)
  Widget buildItem(int index) {
    final forma = context.forma;
    Exercise e = exercises[index];
    final isOn = selected[index];

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
            decoration: formaCard(context, radius: 16).copyWith(
              border: Border.all(
                color: isOn
                    ? forma.primary
                    : (context.formaDark ? forma.border : const Color(0xFFF0ECF8)),
                width: isOn ? 1.6 : 1,
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  tooltip: isOn ? 'Remove from routine' : 'Add to routine',
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    toggleSelected(index);
                  },
                  icon: Icon(
                    isOn ? Icons.check_circle : Icons.circle_outlined,
                    color: isOn ? forma.primary : forma.muted,
                  ),
                ),
                ExerciseImage(
                  name: e.name,
                  width: 72,
                  height: 60,
                  radius: 10,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      toggleSelected(index);
                    },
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
                        Text(
                          '${e.sets} sets × ${e.reps} reps · Rest ${e.rest}',
                          style: TextStyle(color: forma.muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    toggle(index);
                  },
                  icon: Icon(
                    e.expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: forma.text,
                  ),
                ),
              ],
            ),
          ),
          if (e.expanded) ...[
            const SizedBox(height: 8),
            buildDetails(e),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final count = selectedCount;
    final minutes = count * 9;

    return Scaffold(
      backgroundColor: forma.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.arrow_back_ios_new_rounded, color: forma.text, size: 20),
                  ),
                  Expanded(
                    child: Text(
                      'Build a routine',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: forma.text,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text('Cancel'),
                  ),
                  const FormaThemeButton(),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  Text(
                    'Choose the exercises for this routine. You will name it when you save.',
                    style: TextStyle(color: forma.muted, fontSize: 14, height: 1.35),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoTile(
                          icon: Icons.timer_outlined,
                          label: 'Duration',
                          value: 'About $minutes min',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _InfoTile(
                          icon: Icons.fitness_center,
                          label: 'Exercises',
                          value: '$count',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Exercises',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: forma.text,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (int i = 0; i < exercises.length; i++) buildItem(i),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: FormaPrimaryButton(
                label: 'Save routine',
                onPressed: () async {
                  List<Exercise> chosen = [];
                  for (int i = 0; i < exercises.length; i++) {
                    if (!selected[i]) continue;
                    final e = exercises[i];
                    chosen.add(
                      Exercise(e.name, e.sets, e.reps, e.rest, e.weight, false),
                    );
                  }
                  if (chosen.isEmpty) {
                    showMessage('Select at least one exercise');
                    return;
                  }

                  final name = await askRoutineName();
                  if (name == null) return;

                  String equipment = '';
                  for (var e in chosen) {
                    if (equipment.isEmpty) {
                      equipment = e.name;
                    } else {
                      equipment = '$equipment · ${e.name}';
                    }
                  }

                  if (!context.mounted) return;
                  Navigator.pop(
                    context,
                    RoutineData(
                      name,
                      '${chosen.length} exercises · About ${chosen.length * 9} min',
                      equipment,
                      'Saved routine',
                      chosen,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: formaCard(context, radius: 16),
      child: Row(
        children: [
          Icon(icon, size: 18, color: forma.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: forma.muted, fontSize: 11)),
                Text(
                  value,
                  style: TextStyle(
                    color: forma.text,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Le contrôleur vit avec la fenêtre, pour rester valide si le thème change.
class RoutineNameDialog extends StatefulWidget {
  final String confirmLabel;

  const RoutineNameDialog({super.key, this.confirmLabel = 'Save'});

  @override
  State<RoutineNameDialog> createState() => _RoutineNameDialogState();
}

class _RoutineNameDialogState extends State<RoutineNameDialog> {
  final TextEditingController controller = TextEditingController();
  String? error;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void submit() {
    final name = controller.text.trim();
    if (name.isEmpty) {
      setState(() {
        error = 'Enter a name';
      });
      return;
    }
    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return AlertDialog(
      backgroundColor: forma.surface,
      title: Text(
        'Name your routine',
        style: TextStyle(color: forma.text, fontWeight: FontWeight.w800),
      ),
      content: TextField(
        controller: controller,
        autofocus: true,
        style: TextStyle(color: forma.text, fontSize: 16),
        decoration: InputDecoration(
          hintText: 'e.g. Leg Day',
          errorText: error,
        ),
        onSubmitted: (_) => submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
