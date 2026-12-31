import 'package:material_ui/material_ui.dart';

class AppColors {
  static const brown = Color(0xFF43281D);
  static const ink = Color(0xFF241712);
  static const mute = Color(0xFF7A685E);
  static const line = Color(0xFFF0E8E3);
  static const ground = Color(0xFFFAF6F3);
  static const tint = Color(0xFFF7EDE6);
  static const card = Color(0xFFFFFFFF);
  static const vm = Color(0xFFDB4D28);
  static const vmt = Color(0xFFB23E1B);
  static const ok = Color(0xFF2F6B4A);
  static const bad = Color(0xFFB3261E);
  static const warm = Color(0xFF8A553B);
}

class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.brown,
        primary: AppColors.brown,
        surface: AppColors.ground,
      ),
      scaffoldBackgroundColor: AppColors.ground,
      fontFamily: 'Roboto',
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.ink,
      ),
    );
  }

  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8A553B), Color(0xFF5A3323), Color(0xFF38200F)],
  );

  static const cardShadow = [
    BoxShadow(color: Color(0x0A5A3323), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x405A3323), blurRadius: 30, offset: Offset(0, 14), spreadRadius: -18),
  ];
}

String inr(num value) {
  final v = value.toStringAsFixed(2);
  final parts = v.split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'(\d)(?=(\d{2})+(\d)(?!\d))'),
    (m) => '${m[1]},',
  );
  return '₹$whole.${parts[1]}';
}

String nf(num value) {
  final whole = value.round().toString();
  return whole.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{2})+(\d)(?!\d))'),
    (m) => '${m[1]},',
  );
}
