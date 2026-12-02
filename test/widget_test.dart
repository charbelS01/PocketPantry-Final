import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocket_pantry/app.dart';
import 'package:pocket_pantry/data/barcode_lookup_service.dart';
import 'package:pocket_pantry/data/local_pantry_repository.dart';
import 'package:pocket_pantry/data/pantry_repository.dart';
import 'package:pocket_pantry/domain/expiry_status.dart';
import 'package:pocket_pantry/domain/pantry_item.dart';
import 'package:pocket_pantry/domain/storage_location.dart';
import 'package:pocket_pantry/presentation/pantry_controller.dart';
import 'package:pocket_pantry/presentation/widgets/status_label.dart';
import 'package:shared_preferences/shared_preferences.dart';

final today = DateTime(2026, 12, 2);

PantryItem item(String name, int daysFromToday) => PantryItem(
  id: name,
  name: name,
  expiryDate: DateTime(today.year, today.month, today.day + daysFromToday),
  location: StorageLocation.fridge,
  createdAt: today,
);

/// A fake Open Food Facts server.
MockClient fakeServer({String? productName, bool offline = false}) =>
    MockClient((request) async {
      if (offline) throw const SocketException('offline');
      if (productName == null) {
        return http.Response(jsonEncode({'status': 0}), 404);
      }
      return http.Response(
        jsonEncode({
          'status': 1,
          'product': {'product_name': productName},
        }),
        200,
      );
    });

/// Storage that takes 200 ms to save, like a slow phone.
class SlowRepository implements PantryRepository {
  @override
  Future<List<PantryItem>> loadItems() async => [];

  @override
  Future<void> saveItems(List<PantryItem> items) =>
      Future.delayed(const Duration(milliseconds: 200));
}

/// Starts the app on a phone-sized screen, with a frozen "today",
/// fake storage and a fake web service.
Future<PantryController> startApp(
  WidgetTester tester, {
  List<PantryItem> items = const [],
  http.Client? server,
  PantryRepository? repository,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  if (repository == null) {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    repository = LocalPantryRepository(prefs);
    await repository.saveItems(items);
  }

  final controller = PantryController(
    repository: repository,
    clock: () => today,
  );
  await controller.load();

  await tester.pumpWidget(
    PocketPantryApp(
      controller: controller,
      lookupService: BarcodeLookupService(client: server ?? fakeServer()),
    ),
  );
  await tester.pumpAndSettle();
  return controller;
}

Finder get barcodeField => find.byType(TextField).at(0);
Finder get nameField => find.byType(TextField).at(1);

void main() {
  testWidgets('empty pantry: title count and empty message', (tester) async {
    await startApp(tester);

    expect(find.text('PocketPantry (0)'), findsOneWidget);
    expect(find.text('Your pantry is empty'), findsOneWidget);
  });

  testWidgets('list: count, Rule B order and the three statuses', (
    tester,
  ) async {
    await startApp(
      tester,
      items: [
        item('Rice', 30), // OK
        item('Milk', 2), // Soon
        item('Bread', -1), // Expired
        item('Apples', 2), // Soon, same day as Milk → A–Z first
      ],
    );

    expect(find.text('PocketPantry (4)'), findsOneWidget);

    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(top('Bread'), lessThan(top('Apples')));
    expect(top('Apples'), lessThan(top('Milk')));
    expect(top('Milk'), lessThan(top('Rice')));

    expect(find.text('1 day ago'), findsOneWidget);
    expect(find.text('in 2 days'), findsNWidgets(2));
    expect(find.text('in 30 days'), findsOneWidget);
    Finder label(ExpiryStatus status) => find.byWidgetPredicate(
      (widget) => widget is StatusLabel && widget.status == status,
    );
    expect(label(ExpiryStatus.expired), findsOneWidget);
    expect(label(ExpiryStatus.soon), findsNWidgets(2));
    expect(label(ExpiryStatus.ok), findsOneWidget);
  });

  testWidgets('saving an empty form shows every error and saves nothing', (
    tester,
  ) async {
    final controller = await startApp(tester);

    await tester.tap(find.text('Add item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Name is required'), findsOneWidget);
    expect(find.text('Choose an expiry date'), findsOneWidget);
    expect(find.text('Choose where it is stored'), findsOneWidget);
    expect(controller.count, 0);
  });

  testWidgets('a name longer than 40 characters is rejected', (tester) async {
    await startApp(tester);
    await tester.tap(find.text('Add item'));
    await tester.pumpAndSettle();

    await tester.enterText(nameField, 'a' * 41);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.textContaining('at most 40 characters'), findsOneWidget);
  });

  testWidgets('add an item: it appears in the list and is saved', (
    tester,
  ) async {
    final controller = await startApp(tester);

    await tester.tap(find.text('Add item'));
    await tester.pumpAndSettle();
    await tester.enterText(nameField, 'Yogurt');

    // Expiry date with the date picker: today is 2 Dec 2026, pick the 5th.
    await tester.tap(find.text('Expiry date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Storage location from the list.
    await tester.tap(find.text('Storage location'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fridge').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('PocketPantry (1)'), findsOneWidget);
    expect(find.text('Yogurt'), findsOneWidget);
    expect(find.text('in 3 days'), findsOneWidget);

    final saved = await controller.repository.loadItems();
    expect(saved.single.name, 'Yogurt');
    expect(saved.single.location, StorageLocation.fridge);
  });

  testWidgets('tapping Save twice quickly saves the item once', (tester) async {
    final controller = await startApp(tester, repository: SlowRepository());

    await tester.tap(find.text('Add item'));
    await tester.pumpAndSettle();
    await tester.enterText(nameField, 'Yogurt');
    await tester.tap(find.text('Expiry date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Storage location'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fridge').last);
    await tester.pumpAndSettle();

    // Two taps before the screen has had time to close.
    await tester.tap(find.text('Save'));
    await tester.tap(find.text('Save'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(controller.count, 1);
    expect(find.text('PocketPantry (1)'), findsOneWidget);
  });

  testWidgets('the filter is reset when the pantry becomes empty', (
    tester,
  ) async {
    final controller = await startApp(tester, items: [item('Milk', 2)]);

    // Show only Soon items, then delete the only one.
    await tester.tap(find.text('Soon').first);
    await tester.pumpAndSettle();
    await controller.delete('Milk');
    await tester.pumpAndSettle();
    expect(find.text('Your pantry is empty'), findsOneWidget);

    // A new OK item must be visible: the hidden filter is gone.
    await controller.add(item('Rice', 30));
    await tester.pumpAndSettle();
    expect(find.text('Rice'), findsOneWidget);
  });

  group('barcode lookup', () {
    Future<void> lookUp(WidgetTester tester, http.Client server) async {
      await startApp(tester, server: server);
      await tester.tap(find.text('Add item'));
      await tester.pumpAndSettle();
      await tester.enterText(barcodeField, '3017624010701');
      await tester
          .pump(); // the Look up button is enabled once a barcode is typed
      await tester.tap(find.text('Look up'));
      await tester.pumpAndSettle();
    }

    testWidgets('found → fills the name', (tester) async {
      await lookUp(tester, fakeServer(productName: 'Nutella'));
      expect(find.text('Nutella'), findsOneWidget); // inside the name field
      expect(find.text('Product found'), findsOneWidget);
    });

    testWidgets('the other fields keep their errors after a lookup', (
      tester,
    ) async {
      await startApp(tester, server: fakeServer(productName: 'Nutella'));
      await tester.tap(find.text('Add item'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Choose an expiry date'), findsOneWidget);

      await tester.enterText(barcodeField, '3017624010701');
      await tester.pump();
      await tester.tap(find.text('Look up'));
      await tester.pumpAndSettle();

      expect(find.text('Product found'), findsOneWidget);
      expect(find.text('Name is required'), findsNothing); // name filled
      expect(find.text('Choose an expiry date'), findsOneWidget);
      expect(find.text('Choose where it is stored'), findsOneWidget);
    });

    testWidgets('typing a barcode does not mark the other fields red', (
      tester,
    ) async {
      await startApp(tester, server: fakeServer());
      await tester.tap(find.text('Add item'));
      await tester.pumpAndSettle();

      await tester.enterText(barcodeField, '123');
      await tester.pump();

      expect(find.text('Name is required'), findsNothing);
      expect(find.text('Choose an expiry date'), findsNothing);
      expect(find.text('Choose where it is stored'), findsNothing);
    });

    testWidgets('not found → "Product not found"', (tester) async {
      await lookUp(tester, fakeServer());
      expect(find.text('Product not found'), findsOneWidget);
    });

    testWidgets('while waiting: spinner and disabled button', (tester) async {
      final answer = Completer<http.Response>();
      await startApp(tester, server: MockClient((_) => answer.future));
      await tester.tap(find.text('Add item'));
      await tester.pumpAndSettle();
      await tester.enterText(barcodeField, '3017624010701');
      await tester.pump();
      await tester.tap(find.text('Look up'));
      await tester.pump();

      final spinner = find.byType(CircularProgressIndicator);
      expect(spinner, findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.ancestor(of: spinner, matching: find.byType(FilledButton)),
      );
      expect(button.onPressed, isNull); // disabled

      answer.complete(http.Response(jsonEncode({'status': 0}), 404));
      await tester.pumpAndSettle();
      expect(find.text('Product not found'), findsOneWidget);
    });

    testWidgets('offline → "No connection, try again"', (tester) async {
      await lookUp(tester, fakeServer(offline: true));
      expect(find.text('No connection, try again'), findsOneWidget);
    });
  });

  testWidgets('delete: Cancel keeps the item, Delete removes it', (
    tester,
  ) async {
    final controller = await startApp(tester, items: [item('Milk', 2)]);

    await tester.tap(find.text('Milk'));
    await tester.pumpAndSettle();

    // Cancel: nothing happens.
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Milk?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(controller.count, 1);

    // Delete: the item is removed and we are back on the empty list.
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await tester.pumpAndSettle();

    expect(controller.count, 0);
    expect(find.text('Your pantry is empty'), findsOneWidget);
  });

  testWidgets('edit: the changes are saved and shown', (tester) async {
    final controller = await startApp(tester, items: [item('Milk', 2)]);

    await tester.tap(find.text('Milk'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit item'), findsOneWidget);
    await tester.enterText(nameField, 'Oat milk');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // Back on the detail screen, which shows the new name.
    expect(find.text('Oat milk'), findsOneWidget);
    expect(controller.items.single.name, 'Oat milk');
  });

  testWidgets('edit: a past day cannot be picked', (tester) async {
    await startApp(tester, items: [item('Milk', 2)]); // Dec 4
    await tester.tap(find.text('Milk'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Expiry date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'), warnIfMissed: false); // Dec 1 is greyed
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('Dec 4, 2026'), findsOneWidget); // unchanged
  });

  testWidgets('edit: an expired item keeps its date and can be renamed', (
    tester,
  ) async {
    final controller = await startApp(tester, items: [item('Bread', -2)]);
    await tester.tap(find.text('Bread'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    await tester.enterText(nameField, 'Old bread');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final saved = controller.items.single;
    expect(saved.name, 'Old bread');
    expect(saved.expiryDate, DateTime(2026, 11, 30));
  });
}
