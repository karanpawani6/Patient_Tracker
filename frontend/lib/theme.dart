import 'package:flutter/material.dart';

/// The app's look in one place: the green-and-white colours, the fonts and
/// the shape of cards, buttons and fields. main.dart uses it, and so does
/// the screenshot tool (test_screenshots/), so both always match.
///
/// Every colour comes from one teal seed (Material 3 builds the matching
/// shades), so the app stays green and white. Pages have a very light
/// green-grey background and content sits on white cards with a thin soft
/// border, which separates sections without heavy shadows.
ThemeData buildAppTheme() {
  final colors = ColorScheme.fromSeed(seedColor: Colors.teal);
  final base = ThemeData(
    colorScheme: colors,
    useMaterial3: true,
    // English and numbers in Roboto; letters Roboto does not have
    // (Urdu) in Nastaliq. Both are bundled (pubspec.yaml), because a
    // browser cannot use Windows' own fonts.
    fontFamily: 'Roboto',
    fontFamilyFallback: const ['NotoNastaliqUrdu'],
  );
  final text = base.textTheme;
  const radius = 16.0;
  final softBorder = BorderSide(color: colors.outlineVariant.withAlpha(140));

  return base.copyWith(
    scaffoldBackgroundColor: colors.surfaceContainerLow,

    // Titles a little bolder than Material's default, so a page reads as
    // "heading, then content" at a glance.
    textTheme: text.copyWith(
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    ),

    appBarTheme: AppBarTheme(
      backgroundColor: colors.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      // Sizes are set here directly: ThemeData's own text styles get their
      // sizes only later (Theme.of), so text.titleLarge has none yet.
      titleTextStyle: TextStyle(
        fontFamily: 'Roboto',
        fontFamilyFallback: const ['NotoNastaliqUrdu'],
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
    ),

    // White cards with a thin border instead of a shadow.
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: softBorder,
      ),
    ),

    // Phones: white bar; labels small enough that "Appointments" (and the
    // Urdu labels) fit on one line under five icons.
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      indicatorColor: colors.primaryContainer,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: 'Roboto',
          fontFamilyFallback: const ['NotoNastaliqUrdu'],
          fontSize: 11.5,
          color: colors.onSurface,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w500,
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: colors.surfaceContainerLowest,
      indicatorColor: colors.primaryContainer,
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerLowest,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      side: softBorder,
    ),
    dividerTheme: DividerThemeData(color: colors.outlineVariant.withAlpha(120)),
  );
}

/// Small grey capital caption above a value ("NEXT APPOINTMENT"), used on
/// the overview cards.
TextStyle? captionStyle(BuildContext context) {
  final theme = Theme.of(context);
  return theme.textTheme.labelSmall?.copyWith(
    color: theme.colorScheme.onSurfaceVariant,
    letterSpacing: 0.8,
    fontWeight: FontWeight.w600,
  );
}

/// A list row drawn as its own white card: used by the staff lists
/// (patients, staff, logs, the doctor's day) with small gaps between rows.
Color tileColor(BuildContext context) =>
    Theme.of(context).colorScheme.surfaceContainerLowest;

ShapeBorder tileShape(BuildContext context) => RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(14),
  side: BorderSide(
    color: Theme.of(context).colorScheme.outlineVariant.withAlpha(140),
  ),
);
