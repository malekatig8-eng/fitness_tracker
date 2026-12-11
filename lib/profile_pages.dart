import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'models/user_profile.dart';
import 'services/fitness_store.dart';

const Color _plum = Color(0xFF7B2150);
const Color _lightPink = Color(0xFFF7ECF1);

class ProfileSetupPage extends StatefulWidget {
  final bool isEditing;

  const ProfileSetupPage({super.key, this.isEditing = false});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _ageController;
  late final TextEditingController _heightController;
  late final TextEditingController _weightController;
  FitnessExperience? _experience;
  ActivityLevel? _activityLevel;
  FitnessGoal? _goal;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final profile = FitnessStore.instance.currentProfile;
    _ageController = TextEditingController(text: profile?.age.toString() ?? '');
    _heightController = TextEditingController(
      text: profile?.height.toStringAsFixed(0) ?? '',
    );
    _weightController = TextEditingController(
      text: profile?.weight.toStringAsFixed(1) ?? '',
    );
    _experience = profile?.fitnessExperience;
    _activityLevel = profile?.activityLevel;
    _goal = profile?.goal;
  }

  @override
  void dispose() {
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  String? _validateNumber(
    String? value, {
    required String label,
    required double minimum,
    required double maximum,
    bool wholeNumber = false,
  }) {
    final number = double.tryParse(value?.trim() ?? '');
    if (number == null || !number.isFinite) {
      return 'Enter a valid $label.';
    }
    if (number < minimum || number > maximum) {
      return '$label must be between ${minimum.toStringAsFixed(0)} and ${maximum.toStringAsFixed(0)}.';
    }
    if (wholeNumber && number != number.roundToDouble()) {
      return '$label must be a whole number.';
    }
    return null;
  }

  Future<void> _saveProfile() async {
    if (_isSaving) {
      return;
    }
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_experience == null || _activityLevel == null || _goal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all profile fields.')),
      );
      return;
    }

    final userId = FitnessStore.instance.currentUser?.userId;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in before saving a profile.')),
      );
      return;
    }

    final profile = UserProfile(
      userId: userId,
      age: int.parse(_ageController.text.trim()),
      height: double.parse(_heightController.text.trim()),
      weight: double.parse(_weightController.text.trim()),
      fitnessExperience: _experience!,
      activityLevel: _activityLevel!,
      goal: _goal!,
    );

    setState(() => _isSaving = true);
    try {
      await FitnessStore.instance.saveProfileForCurrentUser(profile);
    } on FirebaseException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message ?? 'Could not save your profile.'),
          ),
        );
      }
      return;
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }

    if (!mounted) {
      return;
    }
    if (widget.isEditing) {
      Navigator.pop(context);
    } else {
      Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _plum,
        title: Text(widget.isEditing ? 'Edit profile' : 'Profile setup'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                widget.isEditing
                    ? 'Update your fitness profile'
                    : 'Tell us a little about yourself',
                style: const TextStyle(
                  color: _plum,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your profile is saved to your FitTrack account.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 20),
              _numberField(
                label: 'Age',
                controller: _ageController,
                suffix: 'years',
                validator: (value) => _validateNumber(
                  value,
                  label: 'Age',
                  minimum: 1,
                  maximum: 120,
                  wholeNumber: true,
                ),
              ),
              const SizedBox(height: 14),
              _numberField(
                label: 'Height',
                controller: _heightController,
                suffix: 'cm',
                validator: (value) => _validateNumber(
                  value,
                  label: 'Height',
                  minimum: 50,
                  maximum: 300,
                ),
              ),
              const SizedBox(height: 14),
              _numberField(
                label: 'Weight',
                controller: _weightController,
                suffix: 'kg',
                validator: (value) => _validateNumber(
                  value,
                  label: 'Weight',
                  minimum: 10,
                  maximum: 500,
                ),
              ),
              const SizedBox(height: 18),
              _dropdown<FitnessExperience>(
                label: 'Fitness experience',
                value: _experience,
                values: FitnessExperience.values,
                labelFor: fitnessExperienceLabel,
                onChanged: (value) => setState(() => _experience = value),
              ),
              const SizedBox(height: 14),
              _dropdown<ActivityLevel>(
                label: 'Activity experience',
                value: _activityLevel,
                values: ActivityLevel.values,
                labelFor: activityLevelLabel,
                onChanged: (value) => setState(() => _activityLevel = value),
              ),
              const SizedBox(height: 14),
              _dropdown<FitnessGoal>(
                label: 'Main fitness goal',
                value: _goal,
                values: FitnessGoal.values,
                labelFor: fitnessGoalLabel,
                onChanged: (value) => setState(() => _goal = value),
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _plum,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(widget.isEditing ? 'Save changes' : 'Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _numberField({
    required String label,
    required TextEditingController controller,
    required String suffix,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        filled: true,
        fillColor: _lightPink,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _dropdown<T>({
    required String label,
    required T? value,
    required List<T> values,
    required String Function(T) labelFor,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: _lightPink,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      items: values
          .map(
            (item) =>
                DropdownMenuItem<T>(value: item, child: Text(labelFor(item))),
          )
          .toList(),
      onChanged: onChanged,
      validator: (selected) => selected == null ? 'Choose $label.' : null,
    );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    FitnessStore.instance.addListener(_refresh);
  }

  @override
  void dispose() {
    FitnessStore.instance.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = FitnessStore.instance;
    final user = store.currentUser;
    final profile = store.currentProfile;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _plum,
        title: const Text('Profile'),
      ),
      body: user == null || profile == null
          ? const Center(child: Text('No profile is available.'))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: _lightPink,
                  child: const Icon(Icons.person, color: _plum, size: 38),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    user.displayName,
                    style: const TextStyle(
                      color: _plum,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Center(
                  child: Text(
                    user.email,
                    style: const TextStyle(color: Colors.black54),
                  ),
                ),
                const SizedBox(height: 24),
                _profileRow('Age', '${profile.age} years'),
                _profileRow('Height', '${profile.height} cm'),
                _profileRow('Weight', '${profile.weight} kg'),
                _profileRow(
                  'Fitness experience',
                  fitnessExperienceLabel(profile.fitnessExperience),
                ),
                _profileRow(
                  'Activity experience',
                  activityLevelLabel(profile.activityLevel),
                ),
                _profileRow('Main goal', fitnessGoalLabel(profile.goal)),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (context) =>
                            const ProfileSetupPage(isEditing: true),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _plum,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Edit profile'),
                ),
              ],
            ),
    );
  }

  Widget _profileRow(String label, String value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: const TextStyle(color: Colors.black54)),
      trailing: Text(
        value,
        style: const TextStyle(color: _plum, fontWeight: FontWeight.w600),
      ),
    );
  }
}
