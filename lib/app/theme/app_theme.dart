import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // ============================================================
  // Brand Colors - Teal primary with semantic extensions
  // ============================================================
  static const Color _primarySeed = Color(0xFF00796B);

  // Semantic colors for transaction types
  static const Color expenseColor = Color(0xFFE53935);
  static const Color incomeColor = Color(0xFF2E7D32);
  static const Color savingColor = Color(0xFF1565C0);
  static const Color warningColor = Color(0xFFF57C00);

  // ============================================================
  // Light Theme
  // ============================================================
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSwatch(
      primarySwatch: _createMaterialColor(_primarySeed),
      accentColor: _primarySeed,
      brightness: Brightness.light,
    ).copyWith(
      surface: Colors.white,
      background: const Color(0xFFF8FAFC),
      onSurface: const Color(0xFF1E293B),
      onBackground: const Color(0xFF1E293B),
    );

    final textTheme = _buildTextTheme(colorScheme);

    return ThemeData(
      useMaterial3: false,
      primaryColor: _primarySeed,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),

      // AppBar
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: const Color(0xFF1E293B),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
        actionsIconTheme: const IconThemeData(color: Color(0xFF1E293B)),
      ),

      // Card
      cardTheme: CardTheme(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: const Color(0xFFF1F5F9),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),

      // ElevatedButton
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          backgroundColor: _primarySeed,
          foregroundColor: Colors.white,
        ),
      ),

      // OutlinedButton
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          side: BorderSide(color: Colors.grey.shade400, width: 1.5),
        ),
      ),

      // TextButton
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),

      // FloatingActionButton
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 2,
        focusElevation: 4,
        hoverElevation: 4,
        highlightElevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        extendedIconLabelSpacing: 8,
        backgroundColor: _primarySeed,
      ),

      // InputDecoration
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey.shade100,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _primarySeed, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: expenseColor, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: expenseColor, width: 2),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
        hintStyle: textTheme.bodyMedium?.copyWith(color: Colors.grey.shade400),
        errorStyle: textTheme.bodySmall?.copyWith(color: expenseColor, fontWeight: FontWeight.w500),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        prefixIconColor: Colors.grey.shade500,
        suffixIconColor: Colors.grey.shade500,
      ),

      // Chip
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w500),
        side: BorderSide(color: Colors.grey.shade300),
        backgroundColor: Colors.grey.shade100,
        selectedColor: _primarySeed.withOpacity(0.12),
        secondarySelectedColor: _primarySeed.withOpacity(0.12),
        deleteIconColor: Colors.grey.shade500,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),

      // BottomNavigationBar
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        elevation: 0,
        backgroundColor: Colors.white,
        selectedItemColor: _primarySeed,
        unselectedItemColor: Colors.grey.shade500,
        selectedLabelStyle: textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w500),
        type: BottomNavigationBarType.fixed,
      ),

      // Divider
      dividerTheme: DividerThemeData(
        color: Colors.grey.shade200,
        thickness: 1,
        space: 1,
      ),

      // ListTile
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: Colors.transparent,
        selectedTileColor: _primarySeed.withOpacity(0.12),
        iconColor: Colors.grey.shade600,
        textColor: const Color(0xFF1E293B),
      ),

      // Dialog
      dialogTheme: DialogTheme(
        elevation: 8,
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      ),

      // BottomSheet
      bottomSheetTheme: const BottomSheetThemeData(
        elevation: 8,
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        modalBackgroundColor: Colors.white,
      ),

      // SnackBar
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: const Color(0xFF1E293B),
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        actionTextColor: _primarySeed,
        elevation: 4,
      ),

      // ProgressIndicator
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: _primarySeed,
      ),

      // Slider
      sliderTheme: SliderThemeData(
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
        activeTrackColor: _primarySeed,
        inactiveTrackColor: _primarySeed.withOpacity(0.2),
        thumbColor: _primarySeed,
        overlayColor: _primarySeed.withOpacity(0.12),
        valueIndicatorColor: _primarySeed,
        valueIndicatorTextStyle: textTheme.labelSmall?.copyWith(color: Colors.white),
      ),

      // TabBar
      tabBarTheme: TabBarTheme(
        labelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500),
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: _primarySeed.withOpacity(0.12),
        ),
        labelColor: _primarySeed,
        unselectedLabelColor: Colors.grey.shade600,
      ),

      // Tooltip
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: Colors.white),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        preferBelow: false,
        verticalOffset: 8,
      ),
    );
  }

  // ============================================================
  // Dark Theme
  // ============================================================
  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSwatch(
      primarySwatch: _createMaterialColor(_primarySeed),
      accentColor: _primarySeed,
      brightness: Brightness.dark,
    ).copyWith(
      surface: const Color(0xFF1E293B),
      background: const Color(0xFF0F172A),
      onSurface: const Color(0xFFF1F5F9),
      onBackground: const Color(0xFFF1F5F9),
    );

    final textTheme = _buildTextTheme(colorScheme);

    return light.copyWith(
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: const Color(0xFF0F172A),
      cardTheme: CardTheme(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.shade700, width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: const Color(0xFFF1F5F9),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: const Color(0xFFF1F5F9),
        ),
        iconTheme: const IconThemeData(color: Color(0xFFF1F5F9)),
        actionsIconTheme: const IconThemeData(color: Color(0xFFF1F5F9)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF334155),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade700),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade700),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _primarySeed, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: expenseColor, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: expenseColor, width: 2),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: Colors.grey.shade400),
        hintStyle: textTheme.bodyMedium?.copyWith(color: Colors.grey.shade500),
        errorStyle: textTheme.bodySmall?.copyWith(color: expenseColor, fontWeight: FontWeight.w500),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        elevation: 8,
        backgroundColor: Color(0xFF1E293B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        modalBackgroundColor: Color(0xFF1E293B),
      ),
      dialogTheme: DialogTheme(
        elevation: 8,
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        contentTextStyle: textTheme.bodyMedium,
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      ),
    );
  }

  // ============================================================
  // Helper to create MaterialColor from a single Color
  // ============================================================
  static MaterialColor _createMaterialColor(Color color) {
    final strengths = <double>[0.05, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9];
    final Map<int, Color> swatch = {};
    final int r = color.red, g = color.green, b = color.blue;

    for (int i = 1; i <= 10; i++) {
      final double strength = strengths[i - 1];
      final int r2 = r + ((255 - r) * strength).round();
      final int g2 = g + ((255 - g) * strength).round();
      final int b2 = b + ((255 - b) * strength).round();
      swatch[i * 100] = Color.fromRGBO(r2, g2, b2, 1);
    }

    return MaterialColor(color.value, swatch);
  }

  // ============================================================
  // Text Theme Builder
  // ============================================================
  static TextTheme _buildTextTheme(ColorScheme colorScheme) {
    final isDark = colorScheme.brightness == Brightness.dark;
    final onSurface = isDark ? Colors.white : const Color(0xFF1E293B);
    final onSurfaceVariant = isDark ? Colors.grey.shade300 : Colors.grey.shade600;

    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 57,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.25,
        color: onSurface,
      ),
      displayMedium: TextStyle(
        fontSize: 45,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        color: onSurface,
      ),
      displaySmall: TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        color: onSurface,
      ),
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        color: onSurface,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        color: onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        color: onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        color: onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
        color: onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.5,
        color: onSurface,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
        color: onSurface,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.4,
        color: onSurfaceVariant,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: onSurface,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        color: onSurfaceVariant,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        color: onSurfaceVariant,
      ),
    ).apply(
      bodyColor: onSurface,
      displayColor: onSurface,
    );
  }
}

// ============================================================
// Extension for easy semantic color access
// ============================================================
extension AppColors on BuildContext {
  Color get expenseColor => AppTheme.expenseColor;
  Color get incomeColor => AppTheme.incomeColor;
  Color get savingColor => AppTheme.savingColor;
  Color get warningColor => AppTheme.warningColor;

  Color get expenseContainer => AppTheme.expenseColor.withOpacity(0.12);
  Color get incomeContainer => AppTheme.incomeColor.withOpacity(0.12);
  Color get savingContainer => AppTheme.savingColor.withOpacity(0.12);
  Color get warningContainer => AppTheme.warningColor.withOpacity(0.12);

  Color get onExpense => Colors.white;
  Color get onIncome => Colors.white;
  Color get onSaving => Colors.white;
  Color get onWarning => Colors.white;

  // Surface colors
  Color get surfaceContainerHighest => Theme.of(this).colorScheme.brightness == Brightness.dark
      ? const Color(0xFF334155)
      : Colors.grey.shade100;

  Color get surfaceContainerLow => Theme.of(this).colorScheme.brightness == Brightness.dark
      ? const Color(0xFF1E293B)
      : const Color(0xFFF1F5F9);

  Color get surfaceContainerLowest => Theme.of(this).colorScheme.brightness == Brightness.dark
      ? const Color(0xFF0F172A)
      : Colors.white;

  Color get outlineVariant => Theme.of(this).colorScheme.brightness == Brightness.dark
      ? Colors.grey.shade700
      : Colors.grey.shade300;

  Color get onSurfaceVariant => Theme.of(this).colorScheme.brightness == Brightness.dark
      ? Colors.grey.shade400
      : Colors.grey.shade600;

  Color get primaryContainer => AppTheme._primarySeed.withOpacity(0.12);
  Color get onPrimaryContainer => AppTheme._primarySeed;
}