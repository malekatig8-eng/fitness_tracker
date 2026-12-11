import 'package:flutter/material.dart';

const Color _plum = Color(0xFF7B2150);
const Color _lightPink = Color(0xFFF7ECF1);
const Color _mediumPink = Color(0xFFF3DCE6);

class MealRecommendation {
  final String name;
  final String description;
  final String category;
  final List<String> ingredients;
  final String preparation;
  final IconData icon;

  const MealRecommendation({
    required this.name,
    required this.description,
    required this.category,
    required this.ingredients,
    required this.preparation,
    required this.icon,
  });
}

class GymRecommendation {
  final String name;
  final String type;
  final List<String> activities;
  final String location;
  final String hours;
  final String description;

  const GymRecommendation({
    required this.name,
    required this.type,
    required this.activities,
    required this.location,
    required this.hours,
    required this.description,
  });
}

const List<MealRecommendation> _meals = [
  MealRecommendation(
    name: 'Chicken & Rice',
    description: 'A simple meal idea with chicken, rice and vegetables.',
    category: 'Lunch',
    ingredients: ['Chicken', 'Rice', 'Vegetables'],
    preparation: 'Serve cooked chicken and rice with vegetables prepared the way you like.',
    icon: Icons.rice_bowl,
  ),
  MealRecommendation(
    name: 'Eggs & Whole Grain Toast',
    description: 'A familiar breakfast with eggs and toast.',
    category: 'Breakfast',
    ingredients: ['Eggs', 'Whole grain bread'],
    preparation:
        'Cook the eggs to your preference and serve with toasted bread.',
    icon: Icons.breakfast_dining,
  ),
  MealRecommendation(
    name: 'Yogurt & Fruit',
    description: 'A quick snack or breakfast with yogurt and fruit.',
    category: 'Snack',
    ingredients: ['Yogurt', 'Fresh fruit'],
    preparation: 'Add sliced fruit to a bowl of yogurt.',
    icon: Icons.icecream_outlined,
  ),
  MealRecommendation(
    name: 'Tuna Pasta',
    description: 'Pasta served with tuna and your choice of vegetables.',
    category: 'Dinner',
    ingredients: ['Pasta', 'Tuna', 'Vegetables'],
    preparation: 'Mix cooked pasta with tuna and vegetables.',
    icon: Icons.dinner_dining,
  ),
  MealRecommendation(
    name: 'Vegetable Omelette',
    description: 'An omelette filled with vegetables.',
    category: 'Breakfast',
    ingredients: ['Eggs', 'Mixed vegetables'],
    preparation: 'Cook the vegetables with beaten eggs in a pan.',
    icon: Icons.egg_alt_outlined,
  ),
  MealRecommendation(
    name: 'Chicken Salad',
    description: 'A salad with cooked chicken and fresh vegetables.',
    category: 'Lunch',
    ingredients: ['Chicken', 'Salad leaves', 'Mixed vegetables'],
    preparation: 'Combine cooked chicken with salad leaves and vegetables.',
    icon: Icons.eco_outlined,
  ),
];

const List<GymRecommendation> _gyms = [
  GymRecommendation(
    name: 'Gym Center',
    type: 'Fitness & Strength',
    activities: ['Strength training', 'Cardio', 'Mobility'],
    location: 'Sample location',
    hours: '08:00 - 21:00',
    description: 'A sample gym listing for strength and general fitness.',
  ),
  GymRecommendation(
    name: 'FitZone',
    type: 'Strength & Cardio',
    activities: ['Strength training', 'Cardio', 'Group training'],
    location: 'Sample location',
    hours: '08:00 - 22:00',
    description: 'A sample gym listing with strength and cardio activities.',
  ),
  GymRecommendation(
    name: 'Power Gym',
    type: 'Fitness & Training',
    activities: ['Strength training', 'Functional training', 'Conditioning'],
    location: 'Sample location',
    hours: '07:00 - 22:00',
    description: 'A sample gym listing for different kinds of training.',
  ),
];

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _plum,
        title: const Text(
          'Discover',
          style: TextStyle(color: _plum, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Explore ideas for your fitness journey',
            style: TextStyle(color: Colors.black54, fontSize: 16),
          ),
          const SizedBox(height: 22),
          _DiscoverCategoryCard(
            icon: Icons.restaurant_menu,
            title: 'Recommended Meals',
            description: 'Simple meal ideas for different times of day',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (context) => const MealRecommendationsPage(),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _DiscoverCategoryCard(
            icon: Icons.fitness_center,
            title: 'Find a Gym',
            description: 'Browse sample gym and activity listings',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (context) => const GymRecommendationsPage(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscoverCategoryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _DiscoverCategoryCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: _lightPink,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          backgroundColor: _mediumPink,
          child: Icon(icon, color: _plum),
        ),
        title: Text(
          title,
          style: const TextStyle(color: _plum, fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(description),
        ),
        trailing: const Icon(Icons.chevron_right, color: _plum),
        onTap: onTap,
      ),
    );
  }
}

class MealRecommendationsPage extends StatelessWidget {
  const MealRecommendationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _plum,
        title: const Text('Recommended Meals'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _meals.length,
        itemBuilder: (context, index) {
          final meal = _meals[index];
          return Card(
            color: _lightPink,
            elevation: 0,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _mediumPink,
                child: Icon(meal.icon, color: _plum),
              ),
              title: Text(
                meal.name,
                style: const TextStyle(
                  color: _plum,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text('${meal.category} · ${meal.description}'),
              trailing: const Icon(Icons.chevron_right, color: _plum),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => MealDetailPage(meal: meal),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class MealDetailPage extends StatelessWidget {
  final MealRecommendation meal;

  const MealDetailPage({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _plum,
        title: Text(meal.name),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _DetailHeading(icon: meal.icon, title: meal.name),
          const SizedBox(height: 8),
          _InfoSection(title: 'Category', content: meal.category),
          _InfoSection(
            title: 'Ingredients',
            content: meal.ingredients.map((item) => '• $item').join('\n'),
          ),
          _InfoSection(title: 'Preparation', content: meal.preparation),
          const SizedBox(height: 8),
          const Text(
            'A simple meal idea. Adjust ingredients to your preference.',
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class GymRecommendationsPage extends StatelessWidget {
  const GymRecommendationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _plum,
        title: const Text('Find a Gym'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Text(
              'Demo listings with sample locations and hours.',
              style: TextStyle(color: Colors.black54),
            ),
          ),
          for (final gym in _gyms)
            Card(
              color: _lightPink,
              elevation: 0,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: _mediumPink,
                  child: Icon(Icons.fitness_center, color: _plum),
                ),
                title: Text(
                  gym.name,
                  style: const TextStyle(
                    color: _plum,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                isThreeLine: true,
                subtitle: Text(
                  '${gym.description}\n'
                  '${gym.type}: ${gym.activities.join(' · ')}\n'
                  '${gym.location}',
                ),
                trailing: const Icon(Icons.chevron_right, color: _plum),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => GymDetailPage(gym: gym),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class GymDetailPage extends StatelessWidget {
  final GymRecommendation gym;

  const GymDetailPage({super.key, required this.gym});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _plum,
        title: Text(gym.name),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const _DetailHeading(
            icon: Icons.fitness_center,
            title: 'Sample gym listing',
          ),
          const SizedBox(height: 8),
          _InfoSection(title: 'Type', content: gym.type),
          _InfoSection(
            title: 'Activities',
            content: gym.activities.map((item) => '• $item').join('\n'),
          ),
          _InfoSection(title: 'Location', content: gym.location),
          _InfoSection(title: 'Opening hours', content: gym.hours),
          const SizedBox(height: 8),
          Text(gym.description, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}

class _DetailHeading extends StatelessWidget {
  final IconData icon;
  final String title;

  const _DetailHeading({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: _lightPink,
          child: Icon(icon, color: _plum),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: _plum,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final String content;

  const _InfoSection({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: _plum,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(content, style: const TextStyle(height: 1.4)),
        ],
      ),
    );
  }
}
