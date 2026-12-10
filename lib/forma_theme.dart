import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _themeKey = 'forma_theme_mode';

class FormaPalette {
  final Color background;
  final Color surface;
  final Color primary;
  final Color primaryDeep;
  final Color text;
  final Color muted;
  final Color border;
  final Color inputFill;
  final Color navBackground;
  final Color chip;
  final LinearGradient primaryGradient;

  const FormaPalette({
    required this.background,
    required this.surface,
    required this.primary,
    required this.primaryDeep,
    required this.text,
    required this.muted,
    required this.border,
    required this.inputFill,
    required this.navBackground,
    required this.chip,
    required this.primaryGradient,
  });

  static const light = FormaPalette(
    background: Color(0xFFF4F1FA),
    surface: Color(0xFFFFFFFF),
    primary: Color(0xFF6D4AFF),
    primaryDeep: Color(0xFF5436E0),
    text: Color(0xFF1B1530),
    muted: Color(0xFF6E6786),
    border: Color(0xFFE4DCF3),
    inputFill: Color(0xFFF7F5FC),
    navBackground: Color(0xFFFFFFFF),
    chip: Color(0xFFEFEAFC),
    primaryGradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xFF7458FF), Color(0xFF9A78FF)],
    ),
  );

  static const dark = FormaPalette(
    background: Color(0xFF121018),
    surface: Color(0xFF1C1A26),
    primary: Color(0xFF8D72FF),
    primaryDeep: Color(0xFF6D4AFF),
    text: Color(0xFFF4F2FA),
    muted: Color(0xFFA39BB8),
    border: Color(0xFF322E44),
    inputFill: Color(0xFF232033),
    navBackground: Color(0xFF16141F),
    chip: Color(0xFF2A2640),
    primaryGradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xFF7A5CFF), Color(0xFFA678FF)],
    ),
  );
}

extension FormaContext on BuildContext {
  FormaPalette get forma {
    return Theme.of(this).brightness == Brightness.dark
        ? FormaPalette.dark
        : FormaPalette.light;
  }

  bool get formaDark => Theme.of(this).brightness == Brightness.dark;
}

BoxDecoration formaCard(BuildContext context, {double radius = 18}) {
  final forma = context.forma;
  return BoxDecoration(
    color: forma.surface,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: context.formaDark ? forma.border : const Color(0xFFF0ECF8),
    ),
    boxShadow: context.formaDark
        ? null
        : [
            BoxShadow(
              color: const Color(0xFF6D4AFF).withValues(alpha: 0.07),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
  );
}

class FormaThemeController extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.light;
  bool _toggleQueued = false;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _mode = prefs.getString(_themeKey) == 'dark'
          ? ThemeMode.dark
          : ThemeMode.light;
      notifyListeners();
    } catch (_) {}
  }

  // Le clavier et l'info-bulle doivent partir avant le changement de thème,
  // sinon Flutter détruit un InheritedWidget qui a encore des dépendants.
  void requestToggle() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_toggleQueued) return;
    _toggleQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _toggleQueued = false;
      toggle();
    });
  }

  Future<void> toggle() async {
    _mode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, isDark ? 'dark' : 'light');
    } catch (_) {}
  }
}

final formaTheme = FormaThemeController();

class FormaThemes {
  static final ThemeData light = _build(FormaPalette.light, Brightness.light);
  static final ThemeData dark = _build(FormaPalette.dark, Brightness.dark);

  static ThemeData _build(FormaPalette p, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.primary,
      onPrimary: Colors.white,
      secondary: p.primaryDeep,
      onSecondary: Colors.white,
      error: const Color(0xFFD4537E),
      onError: Colors.white,
      surface: p.surface,
      onSurface: p.text,
    );

    final radius = BorderRadius.circular(16);
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      splashColor: p.primary.withValues(alpha: 0.08),
      highlightColor: p.primary.withValues(alpha: 0.04),
      dividerColor: p.border,
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: p.text,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        titleTextStyle: TextStyle(
          color: p.text,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: TextStyle(color: p.text, fontSize: 15),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.surface,
        textStyle: TextStyle(color: p.text, fontSize: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: brightness == Brightness.dark ? p.chip : p.text,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      iconTheme: IconThemeData(color: p.text),
      dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.primary,
        selectionColor: p.primary.withValues(alpha: 0.22),
        selectionHandleColor: p.primary,
      ),
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: p.text, fontSize: 16),
        bodyMedium: TextStyle(color: p.text, fontSize: 14),
        bodySmall: TextStyle(color: p.muted, fontSize: 12),
        titleMedium: TextStyle(
          color: p.text,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: TextStyle(
          color: p.text,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
        headlineSmall: TextStyle(
          color: p.text,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.inputFill,
        hintStyle: TextStyle(color: p.muted),
        prefixIconColor: p.muted,
        suffixIconColor: p.muted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: border(p.border),
        enabledBorder: border(p.border),
        focusedBorder: border(p.primary, 1.4),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: p.primary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.primary,
          side: BorderSide(color: p.primary.withValues(alpha: 0.45)),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class FormaThemeButton extends StatelessWidget {
  final Color? color;

  const FormaThemeButton({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final dark = context.formaDark;
    return IconButton(
      onPressed: formaTheme.requestToggle,
      icon: Icon(
        dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
        color: color ?? context.forma.text,
      ),
    );
  }
}

class FormaLogo extends StatelessWidget {
  final bool onPhoto;
  final double mark;
  final String word;

  const FormaLogo({
    super.key,
    this.onPhoto = false,
    this.mark = 42,
    this.word = 'fitrack',
  });

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final markColor = onPhoto ? Colors.white : forma.primary;
    final glyph = onPhoto ? forma.primary : Colors.white;
    final wordColor = onPhoto ? Colors.white : forma.text;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: mark,
          height: mark,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: markColor,
            borderRadius: BorderRadius.circular(mark * 0.28),
          ),
          child: Text(
            'F',
            style: TextStyle(
              color: glyph,
              fontSize: mark * 0.58,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
        ),
        SizedBox(width: mark * 0.24),
        Text(
          word,
          style: TextStyle(
            color: wordColor,
            fontSize: mark * 0.78,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
      ],
    );
  }
}

Widget _buttonLabel(String label) {
  return Text(
    label,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(
      color: Colors.white,
      fontSize: 16,
      fontWeight: FontWeight.w700,
    ),
  );
}

class FormaPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  const FormaPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final button = DecoratedBox(
      decoration: BoxDecoration(
        gradient: forma.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: forma.primary.withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: 16,
              horizontal: expand ? 16 : 18,
            ),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                ],
                if (expand)
                  Flexible(child: _buttonLabel(label))
                else
                  _buttonLabel(label),
              ],
            ),
          ),
        ),
      ),
    );

    if (!expand) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}

class FormaBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const FormaBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = [
    (Icons.home_rounded, 'Today'),
    (Icons.layers_rounded, 'Routines'),
    (Icons.fitness_center_rounded, 'Exercises'),
    (Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    return Material(
      color: forma.navBackground,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: forma.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
            child: Row(
              children: [
                for (var i = 0; i < _items.length; i++)
                  Expanded(
                    child: _NavItem(
                      icon: _items[i].$1,
                      label: _items[i].$2,
                      selected: currentIndex == i,
                      onTap: () => onTap(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final color = selected ? forma.primary : forma.muted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
