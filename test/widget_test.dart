import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fitness/build_a_routine.dart';
import 'package:projet_fitness/fittrack_pages.dart';
import 'package:projet_fitness/forma_theme.dart';
import 'package:projet_fitness/main.dart';
import 'package:projet_fitness/routines.dart';

void main() {
  testWidgets('forma screens keep their actions in both themes', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MyApp());
    expect(find.text('fitrack'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();
    expect(formaTheme.isDark, isTrue);
    expect(
      Theme.of(tester.element(find.text('Get Started'))).brightness,
      Brightness.dark,
    );

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Create account'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Malek');
    await tester.enterText(find.byType(TextField).at(1), 'malek@gmail.com');
    await tester.enterText(find.byType(TextField).at(2), 'secret');
    await tester.enterText(find.byType(TextField).at(3), 'secret');
    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();
    expect(find.text('Malek 👋'), findsOneWidget);
    expect(find.text('Calories'), findsOneWidget);
    expect(find.text('Lower body focus'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Add Activity'), findsOneWidget);
    expect(find.text('Goals'), findsOneWidget);

    await tester.tap(find.text('Add Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Activity name'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('No activity yet'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Goals'));
    await tester.pumpAndSettle();
    expect(find.text('Calorie goal'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(find.text('Signed in'), findsOneWidget);
    expect(find.text('My routines'), findsOneWidget);
    expect(find.text('Aucune routine pour le moment'), findsOneWidget);

    await tester.tap(find.text('Routines'));
    await tester.pumpAndSettle();
    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Full body foundations'), findsOneWidget);

    await tester.tap(find.text('Full body foundations'));
    await tester.pumpAndSettle();
    expect(find.text('4 exercises'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('exercise-image-Goblet squat')).hitTestable(),
    );
    await tester.pumpAndSettle();
    expect(find.text('Description'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create a routine'));
    await tester.pumpAndSettle();
    expect(find.text('Build a routine'), findsOneWidget);
    expect(find.text('Save routine'), findsOneWidget);
    expect(find.text('Hip thrust'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('exercise-image-Hip thrust')).hitTestable(),
    );
    await tester.pumpAndSettle();
    expect(find.text('Description'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Exercises'));
    await tester.pumpAndSettle();
    expect(find.text('Search for an exercise...'), findsOneWidget);
    expect(find.text('Add to routine'), findsOneWidget);
    expect(find.text('2 selected'), findsOneWidget);

    await tester.tap(find.text('Hip thrust'));
    await tester.pumpAndSettle();
    expect(find.text('Description'), findsOneWidget);
    await tester.tap(find.text('Add to routine').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Add to a routine'), findsOneWidget);
    await tester.tap(find.text('Upper body strength'));
    await tester.pumpAndSettle();
    expect(find.text('Added to Upper body strength'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.light_mode_rounded));
    await tester.pumpAndSettle();
    expect(formaTheme.isDark, isFalse);
    expect(
      Theme.of(tester.element(find.text('Add to routine'))).brightness,
      Brightness.light,
    );
  });

  testWidgets('a created routine can drop an exercise or be deleted', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    savedRoutines.clear();
    likedRoutines.clear();
    addTearDown(() {
      savedRoutines.clear();
      likedRoutines.clear();
    });

    final routine = RoutineData(
      'Leg day',
      '2 exercises · About 18 min',
      'Hip thrust · Goblet squat',
      'Saved routine',
      [
        Exercise('Hip thrust', '3', '10-12', '90s', '', false),
        Exercise('Goblet squat', '3', '10-12', '90s', '', false),
      ],
    );
    routineLibrary.addCreated(routine);

    await tester.pumpWidget(
      MaterialApp(
        theme: FormaThemes.light,
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RoutineDetailPage(routine: routine),
                    ),
                  );
                },
                child: const Text('Open routine'),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Open routine'));
    await tester.pumpAndSettle();
    expect(find.text('Hip thrust'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove exercise').first);
    await tester.pumpAndSettle();
    expect(find.text('Remove exercise'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Hip thrust'), findsNothing);
    expect(find.text('Goblet squat'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete routine'));
    await tester.pumpAndSettle();
    expect(find.text('Delete routine'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(savedRoutines, isEmpty);
    expect(find.text('Open routine'), findsOneWidget);
  });

  testWidgets('the name dialog stays valid when the theme changes', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    if (formaTheme.isDark) formaTheme.toggle();

    await tester.pumpWidget(
      ListenableBuilder(
        listenable: formaTheme,
        builder: (context, _) {
          return MaterialApp(
            theme: FormaThemes.light,
            darkTheme: FormaThemes.dark,
            themeMode: formaTheme.mode,
            themeAnimationStyle: AnimationStyle.noAnimation,
            home: Builder(
              builder: (context) {
                return Scaffold(
                  body: TextButton(
                    onPressed: () {
                      showDialog<String>(
                        context: context,
                        builder: (context) => const RoutineNameDialog(),
                      );
                    },
                    child: const Text('Name'),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Legs');
    formaTheme.requestToggle();
    await tester.pumpAndSettle();
    expect(find.text('Name your routine'), findsOneWidget);
    expect(find.text('Legs'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    formaTheme.requestToggle();
    await tester.pumpAndSettle();
    expect(formaTheme.isDark, isFalse);
  });

  testWidgets('admin manages exercises and discover routines', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: FormaThemes.light,
        home: const LoginPage(),
      ),
    );
    await tester.enterText(find.byType(TextField).at(0), 'admin@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'admin');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Exercises'), findsWidgets);
    expect(find.text('Routines'), findsOneWidget);
    expect(find.text('Users'), findsOneWidget);
    expect(find.text('Hip thrust'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);

    await tester.tap(find.text('Routines'));
    await tester.pumpAndSettle();
    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Full body foundations'), findsOneWidget);

    await tester.tap(find.text('Users'));
    await tester.pumpAndSettle();
    expect(find.text('Users on the platform'), findsOneWidget);
    expect(find.text('Platform'), findsOneWidget);

    await tester.tap(find.text('Exercises').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete').at(0));
    await tester.pumpAndSettle();
    expect(find.text('Delete exercise'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Hip thrust'), findsOneWidget);
  });
}
