enum FitnessExperience { beginner, intermediate, advanced }

enum ActivityLevel { newToFitness, occasionallyActive, regularlyActive }

enum FitnessGoal { buildStrength, improveFitness, improveEndurance, stayActive }

String fitnessExperienceLabel(FitnessExperience value) {
  switch (value) {
    case FitnessExperience.beginner:
      return 'Beginner';
    case FitnessExperience.intermediate:
      return 'Intermediate';
    case FitnessExperience.advanced:
      return 'Advanced';
  }
}

String activityLevelLabel(ActivityLevel value) {
  switch (value) {
    case ActivityLevel.newToFitness:
      return 'New to fitness';
    case ActivityLevel.occasionallyActive:
      return 'Occasionally active';
    case ActivityLevel.regularlyActive:
      return 'Regularly active';
  }
}

String fitnessGoalLabel(FitnessGoal value) {
  switch (value) {
    case FitnessGoal.buildStrength:
      return 'Build strength';
    case FitnessGoal.improveFitness:
      return 'Improve fitness';
    case FitnessGoal.improveEndurance:
      return 'Improve endurance';
    case FitnessGoal.stayActive:
      return 'Stay active';
  }
}

class UserProfile {
  final String userId;
  final int age;
  final double height;
  final double weight;
  final FitnessExperience fitnessExperience;
  final ActivityLevel activityLevel;
  final FitnessGoal goal;
  final bool profileCompleted;

  const UserProfile({
    required this.userId,
    required this.age,
    required this.height,
    required this.weight,
    required this.fitnessExperience,
    required this.activityLevel,
    required this.goal,
    this.profileCompleted = true,
  });
}
