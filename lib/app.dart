import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/barcode_lookup_service.dart';
import 'presentation/pantry_controller.dart';
import 'presentation/screens/pantry_list_screen.dart';

/// The root widget: provides the controller and lookup service to every
/// screen, and follows the system light / dark setting.
class PocketPantryApp extends StatelessWidget {
  const PocketPantryApp({
    super.key,
    required this.controller,
    required this.lookupService,
  });

  final PantryController controller;
  final BarcodeLookupService lookupService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: controller),
        Provider.value(value: lookupService),
      ],
      child: MaterialApp(
        title: 'PocketPantry',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: const PantryListScreen(),
      ),
    );
  }
}

/// Material 3 theme built from one green seed color: a soft background,
/// white rounded cards and rounded text fields. The same code builds the
/// light and the dark theme.
ThemeData _theme(Brightness brightness) {
  final colors = ColorScheme.fromSeed(
    seedColor: const Color(0xFF2E7D32),
    brightness: brightness,
  );
  // Cards and fields are lighter than the background in both themes.
  final cardColor = brightness == Brightness.dark
      ? colors.surfaceContainerHighest
      : colors.surfaceContainerLowest;

  return ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: colors.surfaceContainer,
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surfaceContainer,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: colors.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cardColor,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
    ),
  );
}
