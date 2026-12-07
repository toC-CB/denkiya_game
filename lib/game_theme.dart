import 'package:material_ui/material_ui.dart';

class GameTheme {
  static const ink = Color(0xFF28243F);
  static const violet = Color(0xFF755CEB);
  static const aqua = Color(0xFF39C8D6);
  static const pink = Color(0xFFFF799D);
  static const gold = Color(0xFFFFC857);
  static const background = Color(0xFFF6F4FF);
  static const lavender = Color(0xFFEDE9FF);
  static const muted = Color(0xFF7F7A97);

  static const guildBackground = Color(0xFF1E293B);
  static const guildCard = Color(0xFF334155);
  static const guildBorder = Color(0xFFFBBF24);
  static const guildText = Color(0xFFF8FAFC);
  static const guildMuted = Color(0xFFCBD5E1);
  static const expStart = Color(0xFF38BDF8);
  static const expEnd = Color(0xFF06B6D4);

  static LinearGradient expGradientFor(double progress) {
    if (progress >= 0.95) {
      return const LinearGradient(
        colors: [Color(0xFFF97316), Color(0xFFFB923C)],
      );
    }

    if (progress >= 0.8) {
      return const LinearGradient(colors: [guildBorder, Color(0xFFF59E0B)]);
    }

    return const LinearGradient(colors: [expStart, expEnd]);
  }

  static final light = ThemeData(
    useMaterial3: true,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: violet,
          brightness: Brightness.light,
        ).copyWith(
          primary: violet,
          secondary: aqua,
          tertiary: pink,
          surface: Colors.white,
          onSurface: ink,
        ),
    scaffoldBackgroundColor: background,
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      foregroundColor: ink,
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: ink,
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: lavender),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: violet,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFFD8D4E5),
        disabledForegroundColor: Colors.white,
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: ink,
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
