import 'package:material_ui/material_ui.dart';

class AppColors {
  static const Color primary = Color(0xFF0A7E64);
  static const Color primaryDark = Color(0xFF075D4A);
  static const Color primarySoft = Color(0xFFE6F6F2);
  static const Color quickAccent = Color(0xFFE07A00);
  static const Color quickSoft = Color(0xFFFFF3E0);
  static const Color danger = Color(0xFFC62828);
  static const Color dangerSoft = Color(0xFFFDECEC);

  static const Color lightBg = Color(0xFFF4F7F6);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E9E7);
  static const Color lightText = Color(0xFF10201C);
  static const Color lightSubtext = Color(0xFF566B66);

  static const Color darkBg = Color(0xFF0D1412);
  static const Color darkCard = Color(0xFF16201D);
  static const Color darkBorder = Color(0xFF253430);
  static const Color darkText = Color(0xFFE8F1EE);
  static const Color darkSubtext = Color(0xFF96ADA6);
}

class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      primary: AppColors.primary,
      secondary: AppColors.quickAccent,
      surface: AppColors.lightCard,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.lightBg,
      cardTheme: CardThemeData(
        color: AppColors.lightCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.lightBorder),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lightBg,
        foregroundColor: AppColors.lightText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.lightCard,
        indicatorColor: AppColors.primarySoft,
        elevation: 2,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.primary : AppColors.lightSubtext,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.primary : AppColors.lightSubtext,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightCard,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.lightCard,
        selectedColor: AppColors.primary,
        checkmarkColor: Colors.white,
        side: const BorderSide(color: AppColors.lightBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      dividerColor: AppColors.lightBorder,
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
      primary: const Color(0xFF34C1A0),
      secondary: const Color(0xFFFFB041),
      surface: AppColors.darkCard,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.darkBg,
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.darkBorder),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBg,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.darkCard,
        indicatorColor: const Color(0xFF1A3A32),
        elevation: 2,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? const Color(0xFF34C1A0) : AppColors.darkSubtext,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? const Color(0xFF34C1A0) : AppColors.darkSubtext,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkCard,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF34C1A0), width: 1.5),
        ),
      ),
      dividerColor: AppColors.darkBorder,
    );
  }
}

/// Formats numbers using the Indian numbering system: e.g. 124990 -> ₹1,24,990
String formatInr(double value, {bool showZeroAsFree = false}) {
  if (showZeroAsFree && value <= 0) return 'FREE';
  final rounded = value.round();
  final isNegative = rounded < 0;
  final digits = rounded.abs().toString();
  if (digits.length <= 3) {
    return '${isNegative ? '-' : ''}₹$digits';
  }
  final lastThree = digits.substring(digits.length - 3);
  final rest = digits.substring(0, digits.length - 3);
  final buf = StringBuffer();
  for (var i = 0; i < rest.length; i++) {
    buf.write(rest[i]);
    final remaining = rest.length - 1 - i;
    if (remaining > 0 && remaining % 2 == 0) {
      buf.write(',');
    }
  }
  return '${isNegative ? '-' : ''}₹${buf.toString()},$lastThree';
}

String formatCompactCount(int count) {
  if (count >= 100000) {
    return '${(count / 100000).toStringAsFixed(1)}L';
  }
  if (count >= 1000) {
    return '${(count / 1000).toStringAsFixed(count >= 10000 ? 0 : 1)}k';
  }
  return '$count';
}

IconData iconForKey(String key) {
  return switch (key) {
    'phone' => Icons.smartphone_rounded,
    'headphones' => Icons.headphones_rounded,
    'earbuds' => Icons.earbuds_rounded,
    'milk' => Icons.local_drink_rounded,
    'oil' => Icons.water_drop_rounded,
    'tea' => Icons.emoji_food_beverage_rounded,
    'chocolate' => Icons.cookie_rounded,
    'shoe' => Icons.directions_run_rounded,
    'serum' => Icons.spa_rounded,
    'vacuum' => Icons.cleaning_services_rounded,
    'mouse' => Icons.mouse_rounded,
    'laptop' => Icons.laptop_mac_rounded,
    'watch' => Icons.watch_rounded,
    'tv' => Icons.tv_rounded,
    'camera' => Icons.camera_alt_rounded,
    _ => Icons.shopping_bag_rounded,
  };
}
