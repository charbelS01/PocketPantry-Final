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

/// Standard Material 3 theme built from one green seed color.
ThemeData _theme(Brightness brightness) {
  return ThemeData(
    colorSchemeSeed: Colors.green,
    brightness: brightness,
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
}
