import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static final light = _build(const ColorScheme.light(
    primary: Color(0xFF14665A),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFA9D8CE),
    onPrimaryContainer: Color(0xFF14201E),
    surface: Colors.white,
    onSurface: Color(0xFF14201E),
    onSurfaceVariant: Color(0xFF566562),
    surfaceContainer: Color(0xFFF2F5F4),
    outline: Color(0xFF566562),
    outlineVariant: Color(0xFFDFE5E3),
    error: Color(0xFFA8401C),
    inverseSurface: Color(0xFF14201E),
    onInverseSurface: Colors.white,
    inversePrimary: Color(0xFF7FDCC9),
  ));

  static final dark = _build(const ColorScheme.dark(
    primary: Color(0xFF5CC4B0),
    onPrimary: Color(0xFF08211D),
    primaryContainer: Color(0xFF23594F),
    onPrimaryContainer: Color(0xFFECF2F0),
    surface: Color(0xFF121716),
    onSurface: Color(0xFFECF2F0),
    onSurfaceVariant: Color(0xFFA0AFAC),
    surfaceContainer: Color(0xFF1C2422),
    outline: Color(0xFFA0AFAC),
    outlineVariant: Color(0xFF2C3634),
    error: Color(0xFFF09A78),
    inverseSurface: Color(0xFFECF2F0),
    onInverseSurface: Color(0xFF121716),
    inversePrimary: Color(0xFF14665A),
  ));

  static ThemeData _build(ColorScheme colors) {
    final corners = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    final text = Typography.material2021(colorScheme: colors).englishLike.merge(
          colors.brightness == Brightness.dark
              ? Typography.material2021(colorScheme: colors).white
              : Typography.material2021(colorScheme: colors).black,
        );
    OutlineInputBorder border(Color color, [double width = 1.5]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );
    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      textTheme: text.copyWith(
        headlineMedium: text.headlineMedium!
            .copyWith(fontSize: 28, fontWeight: FontWeight.w700, height: 1.2, letterSpacing: -0.3),
        displaySmall: text.displaySmall!
            .copyWith(fontSize: 44, fontWeight: FontWeight.w700, height: 1, letterSpacing: -1),
        titleMedium: text.titleMedium!
            .copyWith(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0),
        bodyLarge: text.bodyLarge!.copyWith(fontSize: 16, letterSpacing: 0),
        bodyMedium: text.bodyMedium!
            .copyWith(fontSize: 14, letterSpacing: 0, color: colors.onSurfaceVariant),
      ),
      appBarTheme: AppBarTheme(backgroundColor: colors.surface, scrolledUnderElevation: 0),
      dividerTheme: DividerThemeData(color: colors.outlineVariant, space: 1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface,
        indicatorColor: colors.primaryContainer,
        height: 68,
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? colors.onPrimaryContainer
                  : colors.onSurfaceVariant,
            )),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        enabledBorder: border(colors.outlineVariant),
        focusedBorder: border(colors.primary, 2),
        contentPadding: const EdgeInsets.all(14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50), shape: corners),
      ),
      chipTheme: ChipThemeData(
        showCheckmark: false,
        shape: corners,
        side: BorderSide(color: colors.outlineVariant, width: 1.5),
        backgroundColor: colors.surface,
        selectedColor: colors.primary,
        labelStyle: text.bodyLarge!.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: WidgetStateColor.resolveWith((states) =>
              states.contains(WidgetState.selected) ? colors.onPrimary : colors.onSurface),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: corners,
          side: BorderSide(color: colors.outlineVariant, width: 1.5),
          selectedBackgroundColor: colors.primaryContainer,
          selectedForegroundColor: colors.onPrimaryContainer,
          foregroundColor: colors.onSurfaceVariant,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
