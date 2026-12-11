import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fitness_tracker/discover_page.dart';
import 'package:fitness_tracker/fittrack_pages.dart';

void main() {
  testWidgets('dashboard opens Discover from its quick actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: const HomePage(),
        routes: {
          '/discover': (context) => const DiscoverPage(),
          '/history': (context) => const Scaffold(),
          '/progress': (context) => const Scaffold(),
          '/profile': (context) => const Scaffold(),
          '/routines': (context) => const Scaffold(),
          '/exercises': (context) => const Scaffold(),
          '/home': (context) => const HomePage(),
        },
      ),
    );

    await tester.ensureVisible(find.text('Discover'));
    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(find.text('Explore ideas for your fitness journey'), findsOneWidget);
  });

  testWidgets('meals open their details from Discover', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DiscoverPage()));
    await tester.tap(find.text('Recommended Meals'));
    await tester.pumpAndSettle();

    expect(find.text('Chicken & Rice'), findsOneWidget);
    await tester.tap(find.text('Chicken & Rice'));
    await tester.pumpAndSettle();

    expect(find.text('Category'), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.textContaining('Chicken'), findsWidgets);
    expect(find.text('Preparation'), findsOneWidget);
  });

  testWidgets('gym entries are identified as samples and show details', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: DiscoverPage()));
    await tester.tap(find.text('Find a Gym'));
    await tester.pumpAndSettle();

    expect(
      find.text('Demo listings with sample locations and hours.'),
      findsOneWidget,
    );
    await tester.tap(find.text('FitZone'));
    await tester.pumpAndSettle();

    expect(find.text('Sample gym listing'), findsOneWidget);
    expect(find.text('Strength & Cardio'), findsOneWidget);
    expect(find.text('Sample location'), findsOneWidget);
    expect(find.text('08:00 - 22:00'), findsOneWidget);
  });
}
