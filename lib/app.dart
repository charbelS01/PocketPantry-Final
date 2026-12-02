import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/barcode_lookup_service.dart';
import 'presentation/pantry_controller.dart';
import 'presentation/screens/pantry_list_screen.dart';

/// The root widget: provides the controller and lookup service to every
/// screen.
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
        theme: _theme(),
        home: const PantryListScreen(),
      ),
    );
  }
}

/// Colors of the app: a light blue-grey background, white cards and a
/// blue accent.
const _background = Color(0xFFEFF3F9);
const _accent = Color(0xFF1E62E6);
const _text = Color(0xFF0E1525);
const _fieldOutline = Color(0xFFD3DAE6);

/// Material 3 theme built from the blue accent, with white rounded cards
/// and rounded text fields.
ThemeData _theme() {
  final colors = ColorScheme.fromSeed(
    seedColor: _accent,
    primary: _accent,
    surface: Colors.white,
    onSurface: _text,
  );

  return ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: _background,
    appBarTheme: const AppBarTheme(
      backgroundColor: _background,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: _text,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      // A light outline when the field is not in use: a thin dark line
      // makes the rounded corners look uneven. Focus (blue) and errors
      // (red) keep their colors.
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _fieldOutline),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: _accent,
      foregroundColor: Colors.white,
    ),
  );
}
