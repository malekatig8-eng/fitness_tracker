import 'package:flutter/material.dart';

import 'admin_page.dart';
import 'app_nav.dart';
import 'exercise_detail.dart';
import 'exercise_images.dart';
import 'forma_theme.dart';
import 'session.dart';
import 'today_pages.dart';

// Pages de Malek (accueil, connexion, compte, tableau de bord).
// Elles n'ont pas de main() : l'application est lancée depuis exercices.dart.

class _PhotoHeader extends StatelessWidget {
  final double height;

  const _PhotoHeader({required this.height});

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF241B3D), Color(0xFF6D4AFF), Color(0xFF120E1C)],
              ),
            ),
          ),
          Image.asset(
            'assets/images/forma_hero.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.center,
            errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.28),
                  Colors.transparent,
                  forma.background.withValues(alpha: 0.55),
                  forma.background,
                ],
                stops: const [0.0, 0.38, 0.78, 1],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _glassIconButton({
  required IconData icon,
  required VoidCallback onPressed,
  String? tooltip,
}) {
  return Material(
    color: Colors.black.withValues(alpha: 0.28),
    shape: const CircleBorder(),
    child: IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, color: Colors.white),
    ),
  );
}

// ============================================================
// WELCOME PAGE
// ============================================================

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final header = MediaQuery.sizeOf(context).height * 0.42;

    return Scaffold(
      backgroundColor: forma.background,
      body: Stack(
        children: [
          _PhotoHeader(height: header),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: _glassIconButton(
                      icon: context.formaDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      onPressed: formaTheme.requestToggle,
                    ),
                  ),
                  SizedBox(height: header * 0.28),
                  const FormaLogo(onPhoto: true, mark: 46),
                  const SizedBox(height: 10),
                  Text(
                    'Train. Track. Improve.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 72),
                  Text(
                    'Your personal\nfitness companion',
                    style: TextStyle(
                      color: forma.text,
                      fontSize: 30,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Strength, progress and consistency in one place.',
                    style: TextStyle(color: forma.muted, fontSize: 15, height: 1.4),
                  ),
                  const SizedBox(height: 32),
                  FormaPrimaryButton(
                    label: 'Get Started',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CreateAccountPage(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginPage(),
                          ),
                        );
                      },
                      child: const Text('Log In'),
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

// ============================================================
// LOGIN PAGE
// ============================================================

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool obscurePassword = true;
  String? error;

  void _openHome() {
    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;
    if (email == 'admin@gmail.com' && password == 'admin') {
      session.signOut();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AdminPage()),
      );
      return;
    }
    final message = session.signIn(email, password);
    if (message != null) {
      setState(() {
        error = message;
      });
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomePage()),
    );
  }

  void _goBack() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const WelcomePage(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final header = MediaQuery.sizeOf(context).height * 0.34;

    return Scaffold(
      backgroundColor: forma.background,
      body: Stack(
        children: [
          _PhotoHeader(height: header + 80),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _glassIconButton(
                        icon: Icons.arrow_back,
                        onPressed: _goBack,
                      ),
                      const Spacer(),
                      _glassIconButton(
                        icon: context.formaDark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                        onPressed: formaTheme.requestToggle,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const FormaLogo(onPhoto: true),
                  const SizedBox(height: 8),
                  Text(
                    'Train. Track. Improve.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: header * 0.42),
                  Text(
                    'Welcome back',
                    style: TextStyle(
                      color: forma.text,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your fitness journey continues here.',
                    style: TextStyle(color: forma.muted, fontSize: 15),
                  ),
                  const SizedBox(height: 22),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'Email',
                      prefixIcon: Icon(Icons.mail_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    decoration: InputDecoration(
                      hintText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (error != null) ...[
                    Text(error!, style: TextStyle(color: forma.primary)),
                    const SizedBox(height: 10),
                  ],
                  FormaPrimaryButton(
                    label: 'Sign in',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: _openHome,
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CreateAccountPage(),
                          ),
                        );
                      },
                      child: const Text('Create an account'),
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

// ============================================================
// CREATE ACCOUNT PAGE
// ============================================================

class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  String? error;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void _createAccount() {
    final message = session.signUp(
      nameController.text,
      emailController.text,
      passwordController.text,
      confirmPasswordController.text,
    );
    if (message != null) {
      setState(() {
        error = message;
      });
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const HomePage()),
      (route) => false,
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: TextStyle(
        color: context.forma.text,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;

    return Scaffold(
      backgroundColor: forma.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.arrow_back, color: forma.text),
                  ),
                  const Spacer(),
                  const FormaThemeButton(),
                ],
              ),
              const SizedBox(height: 8),
              const FormaLogo(),
              const SizedBox(height: 22),
              Text(
                'Create account',
                style: TextStyle(
                  color: forma.text,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Start your fitness journey today',
                style: TextStyle(color: forma.muted, fontSize: 15),
              ),
              const SizedBox(height: 24),
              _label('Full name'),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  hintText: 'Enter your name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 16),
              _label('Email'),
              const SizedBox(height: 8),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'Enter your email',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
              ),
              const SizedBox(height: 16),
              _label('Password'),
              const SizedBox(height: 8),
              TextField(
                controller: passwordController,
                obscureText: obscurePassword,
                decoration: InputDecoration(
                  hintText: 'Create a password',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _label('Confirm password'),
              const SizedBox(height: 8),
              TextField(
                controller: confirmPasswordController,
                obscureText: obscureConfirmPassword,
                decoration: InputDecoration(
                  hintText: 'Confirm your password',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscureConfirmPassword = !obscureConfirmPassword;
                      });
                    },
                    icon: Icon(
                      obscureConfirmPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              if (error != null) ...[
                Text(error!, style: TextStyle(color: forma.primary)),
                const SizedBox(height: 10),
              ],
              FormaPrimaryButton(
                label: 'Create Account',
                onPressed: _createAccount,
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginPage()),
                    );
                  },
                  child: const Text('Already have an account? Login'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// HOME PAGE
// ============================================================

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;

    return Scaffold(
      backgroundColor: forma.background,
      body: Stack(
        children: [
          Positioned(
            top: -90,
            right: -70,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    forma.primary.withValues(alpha: context.formaDark ? 0.28 : 0.16),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Good morning,',
                            style: TextStyle(color: forma.muted, fontSize: 15),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${session.name} 👋',
                            style: TextStyle(
                              color: forma.text,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const FormaThemeButton(),
                    TextButton(
                      onPressed: () {
                        session.signOut();
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginPage(),
                          ),
                          (route) => false,
                        );
                      },
                      child: const Text('Log out'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Ready for your next workout?',
                  style: TextStyle(color: forma.muted, fontSize: 15),
                ),
                const SizedBox(height: 20),
                ListenableBuilder(
                  listenable: activityLog,
                  builder: (context, _) {
                    return Row(
                      children: [
                        _StatCard(
                          icon: Icons.local_fire_department_outlined,
                          value: '${activityLog.calories}',
                          unit: 'kcal',
                          label: 'Calories',
                        ),
                        const SizedBox(width: 10),
                        _StatCard(
                          icon: Icons.timer_outlined,
                          value: '${activityLog.minutes}',
                          unit: 'min',
                          label: 'Workout time',
                        ),
                        const SizedBox(width: 10),
                        _StatCard(
                          icon: Icons.directions_walk_rounded,
                          value: '${activityLog.steps}',
                          unit: '',
                          label: 'Steps',
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 26),
                _SectionTitle(
                  title: 'Your workout',
                  action: 'See all',
                  onAction: () => openAppPage(context, '/routines'),
                ),
                const SizedBox(height: 12),
                _NextWorkoutCard(
                  onStart: () => openAppPage(context, '/routines'),
                ),
                const SizedBox(height: 26),
                _SectionTitle(
                  title: 'Popular exercises',
                  action: 'See all',
                  onAction: () => openAppPage(context, '/exercises'),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 168,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: const [
                      _PopularExercise(
                        name: 'Hip thrust',
                        detail: 'Glutes · Hamstrings',
                      ),
                      _PopularExercise(
                        name: 'Romanian deadlift',
                        detail: 'Hamstrings · Glutes',
                      ),
                      _PopularExercise(
                        name: 'Goblet squat',
                        detail: 'Quads · Glutes',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                Text(
                  'Quick actions',
                  style: TextStyle(
                    color: forma.text,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _ActionCard(
                        icon: Icons.add_circle_outline,
                        title: 'Add Activity',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AddActivityPage(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ActionCard(
                        icon: Icons.history,
                        title: 'History',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HistoryPage(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _ActionCard(
                        icon: Icons.flag_outlined,
                        title: 'Goals',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const GoalsPage(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ActionCard(
                        icon: Icons.person_outline,
                        title: 'Profile',
                        onTap: () {
                          openAppPage(context, '/profile');
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: formaCard(context),
                  child: Row(
                    children: [
                      Icon(
                        Icons.emoji_events_outlined,
                        color: forma.primary,
                        size: 32,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Every workout counts. Keep moving and reach your goals!',
                          style: TextStyle(
                            color: forma.text,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: FormaBottomNav(
        currentIndex: 0,
        onTap: (index) => openMainTab(context, index, 0),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String action;
  final VoidCallback onAction;

  const _SectionTitle({
    required this.title,
    required this.action,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: forma.text,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        TextButton(onPressed: onAction, child: Text(action)),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String unit;
  final String label;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.unit,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          gradient: forma.primaryGradient,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              unit.isEmpty ? ' ' : unit,
              style: TextStyle(
                color: unit.isEmpty
                    ? Colors.transparent
                    : Colors.white.withValues(alpha: 0.8),
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextWorkoutCard extends StatelessWidget {
  final VoidCallback onStart;

  const _NextWorkoutCard({required this.onStart});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: 188,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/forma_strength.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (context, error, stackTrace) {
                return Image.asset(
                  'assets/images/hip_thrust.jpg',
                  fit: BoxFit.cover,
                );
              },
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xCC120E1C)],
                  stops: [0.35, 1],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text(
                    'Lower body focus',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '45 min',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FormaPrimaryButton(
                      label: 'Start workout',
                      icon: Icons.play_arrow_rounded,
                      expand: false,
                      onPressed: onStart,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PopularExercise extends StatelessWidget {
  final String name;
  final String detail;

  const _PopularExercise({required this.name, required this.detail});

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: InkWell(
        onTap: () => openExercisePage(context, name),
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 132,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  imageForExercise(name),
                  width: 132,
                  height: 96,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: forma.text,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: forma.muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          height: 112,
          decoration: formaCard(context),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: forma.primary, size: 28),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: forma.text,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
