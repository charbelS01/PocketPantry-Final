# PocketPantry

**Charbel Tanios Salloum, Student ID 202400563**
GIN528 Mobile Programming · Final Exam Part 1 (take-home) · Fall 2026/2027

PocketPantry records the food you have at home and shows what expires soon, so you use it in time.
It is a Flutter app built only with standard Material 3 widgets and four small packages.

This README is meant to be complete on its own. It covers the rules, how to run the app and the tests, how the code is organised, how every part works, how to change the common things, and, at the end, the **full source code of every file**. Someone (or a tool) reading only this file can understand the app, check it against the brief and change it.

## Contents

1. [My three rules](#1-my-three-rules)
2. [Framework and why](#2-framework-and-why)
3. [Features (requirement checklist)](#3-features-requirement-checklist)
4. [Screenshots](#4-screenshots)
5. [How to run the app](#5-how-to-run-the-app)
6. [How to run the tests](#6-how-to-run-the-tests)
7. [One thing I would improve](#7-one-thing-i-would-improve)
8. [How the app is built](#8-how-the-app-is-built)
9. [How to change things](#9-how-to-change-things)
10. [Full source code](#10-full-source-code)

---

## 1. My three rules

| Rule | How I got it from my ID `202400563` | Value |
|---|---|---|
| **A. Soon threshold** | The last digit is **3** → the table column "3 or 8" | **5 days** |
| **B. Sort order** | The second-to-last digit is **6**, which is even | **By expiry date**: fewest days left first; same days left → A–Z by name |
| **C. Extra field** | 2+0+2+4+0+0+5+6+3 = **22**; 22 ÷ 3 = 7 remainder **1** | **Storage location**: Fridge, Freezer or Pantry, chosen from a list, shown as the word |

**Status rule** (the same for everyone, with my threshold):
`daysLeft = expiry date − today`, counted in calendar days.

| daysLeft | Status | Color |
|---|---|---|
| `< 0` | **Expired** | red |
| `0 … 5` (both included) | **Soon** | amber |
| `> 5` | **OK** | green |

All three rules live in one file, [`lib/core/config/student_rules.dart`](lib/core/config/student_rules.dart). The app and the tests read them from there, so they can never disagree.
The info button (ⓘ) on the list screen shows them inside the app.

---

## 2. Framework and why

**Flutter 3.47.3 with Dart 3.13.3.**

- One codebase runs on Android (the APK for the exam), iOS, macOS and Windows, so the same code also runs on my teammate's Windows PC.
- Material 3 already has every widget the brief asks for: list, form fields with error text, date picker, dropdown, dialog.
- Hot reload made trying changes fast.
- `flutter_test` covers both unit tests (pure logic) and widget tests (whole screens, tapped like a user would).

Packages (all four support Android, iOS, macOS and Windows):

| Package | Version | Used for | Where |
|---|---|---|---|
| `provider` | ^6.1.5+1 | Sharing one `PantryController` with every screen; screens rebuild when it changes | `app.dart`, all screens |
| `shared_preferences` | ^2.5.6 | Saving the items on the device as one JSON string | `data/local_pantry_repository.dart` |
| `http` | ^1.6.0 | Calling the Open Food Facts web service (and `MockClient` in tests) | `data/barcode_lookup_service.dart` |
| `intl` | ^0.20.3 | Formatting dates, e.g. *Dec 5, 2026* | form and detail screens |

Dev only: `flutter_test` (tests) and `flutter_lints` (code style checks, run with `flutter analyze`).

---

## 3. Features (requirement checklist)

| # | Requirement from the brief | How it is done | Where |
|---|---|---|---|
| 1 | **Status rule** | `daysLeft()` counts calendar days; `statusForDaysLeft()` turns it into Expired / Soon / OK with the threshold from Rule A | [`domain/expiry_status.dart`](lib/domain/expiry_status.dart) |
| 2 | **List screen**: name, colored status label, days text, extra field, Rule B order, title `PocketPantry (n)`, *Your pantry is empty*, add button | `PantryListScreen` + `PantryItemTile` + `StatusLabel`; the order comes from `sortPantryItems()` | [`screens/pantry_list_screen.dart`](lib/presentation/screens/pantry_list_screen.dart), [`widgets/pantry_item_tile.dart`](lib/presentation/widgets/pantry_item_tile.dart) |
| 3 | **Add / Edit form**: name required (≤ 40), date picker, no past date when adding, extra field validated, message next to each invalid field, nothing saved until valid | `ItemFormScreen` (a `Form`), rules in `ItemValidators`; the date picker greys out past days | [`screens/item_form_screen.dart`](lib/presentation/screens/item_form_screen.dart), [`domain/item_validators.dart`](lib/domain/item_validators.dart) |
| 4 | **Barcode lookup**: Look up button calls Open Food Facts and fills the name; spinner + disabled button while waiting; *Product not found*; *No connection, try again* | `BarcodeLookupService` returns one of three results (`LookupFound`, `LookupNotFound`, `LookupFailed`); the form shows the message under the barcode field | [`data/barcode_lookup_service.dart`](lib/data/barcode_lookup_service.dart) |
| 5 | **Detail screen**: all fields, Edit, Delete → dialog *Delete &lt;name&gt;?* with Cancel / Delete; only Delete removes | `ItemDetailScreen` + `showDialog<bool>` | [`screens/item_detail_screen.dart`](lib/presentation/screens/item_detail_screen.dart) |
| 6 | **Persistence**: items still there after closing and reopening the app | `LocalPantryRepository` saves the list as JSON in shared_preferences after every change; `main()` loads it before the first frame | [`data/local_pantry_repository.dart`](lib/data/local_pantry_repository.dart) |
| 7 | **Automated tests**: at least 4, including the status rule (−1, 0, threshold, threshold + 1) and the sort rule with its tie-break | **51 tests** in 6 files | [`test/`](test) |

Two small additions that the brief did not ask for:
- **Filter bar** above the list: All / Expired / Soon / OK, each with its count. The order inside a filter is still Rule B.
- **"My rules" dialog** (ⓘ button): shows the three rules and how I got them.

About the date rule: the brief says the date "cannot be in the past when adding". I apply it when editing too, so an item can never be moved to a past date. The one exception is an item that has already expired: it may keep **its own** date, so the user can still fix its name.

---

## 4. Screenshots

All screenshots are from the Android emulator (Android 16) on **2 December 2026**.

| Empty list | List (Rule B order, three statuses) | Filter: Soon |
|---|---|---|
| <img src="docs/screenshots/empty.png" alt="Empty list" width="240"> | <img src="docs/screenshots/list.png" alt="List" width="240"> | <img src="docs/screenshots/filter_soon.png" alt="Filter Soon" width="240"> |
| *Your pantry is empty* and the Add item button | Bread (expired) first, then today, then Apples and Milk on the same day in A–Z order | Only the 4 Soon items, still in Rule B order |

| Add: validation errors | Barcode found | Barcode not found |
|---|---|---|
| <img src="docs/screenshots/form_errors.png" alt="Form errors" width="240"> | <img src="docs/screenshots/lookup_found.png" alt="Lookup found" width="240"> | <img src="docs/screenshots/lookup_not_found.png" alt="Lookup not found" width="240"> |
| Save on an empty form: a message under each field, nothing saved | 3017624010701 → *Product found*, name filled with *Nutella* | 0000000000017 → *Product not found* |

| Date picker | Detail | Edit |
|---|---|---|
| <img src="docs/screenshots/date_picker.png" alt="Date picker" width="240"> | <img src="docs/screenshots/detail.png" alt="Detail" width="240"> | <img src="docs/screenshots/edit.png" alt="Edit" width="240"> |
| Past days (Dec 1) are greyed out | Every field, Edit and Delete | The same form, filled with the item |

| Delete dialog | My rules |
|---|---|
| <img src="docs/screenshots/delete_dialog.png" alt="Delete dialog" width="240"> | <img src="docs/screenshots/rules.png" alt="My rules" width="240"> |
| *Delete Nutella?* with Cancel and Delete | The three rules from my student ID |

---

## 5. How to run the app

**Prerequisite:** the [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.47 or newer. `flutter doctor` should show no problems for the platform you want.

```bash
git clone <repository URL>
cd <repository folder>
flutter pub get
```

| Platform | Command | Notes |
|---|---|---|
| Android phone or emulator | `flutter run` | Start an emulator first (`flutter emulators --launch <name>`) or plug in a phone. With several devices, list them with `flutter devices` and run `flutter run -d <device id>` |
| Android APK | `flutter build apk --release` | Output: `build/app/outputs/flutter-apk/app-release.apk` |
| iOS simulator | `flutter run -d <simulator id>` | Needs a Mac with Xcode |
| Windows | `flutter run -d windows` | Needs Visual Studio 2022 with *Desktop development with C++* |
| macOS | `flutter run -d macos` | Needs Xcode and CocoaPods |

**Barcodes to try:**

| Barcode | Result |
|---|---|
| `3017624010701` | *Product found*, the name becomes **Nutella** |
| `0000000000017` | *Product not found* |
| any barcode with the internet turned off | *No connection, try again* |

**Seeing an Expired item:** the form does not accept past dates, so a new item can never be expired on the day it is added. To show the Expired status, add an item that expires soon, then move the phone or emulator date forward (Settings → System → Date & time) and reopen the app.

---

## 6. How to run the tests

```bash
flutter test          # runs all 51 tests
flutter analyze       # style and error checks: "No issues found!"
```

The tests never use the real network or the real date: "today" is frozen at **2 December 2026**, the storage is an in-memory fake, and the web service is a `MockClient`.

| File | Tests | What it checks |
|---|---|---|
| [`status_rule_test.dart`](test/status_rule_test.dart) | 11 | Threshold is 5; daysLeft −1 → Expired, 0 → Soon, 5 → Soon, 6 → OK; far past/future; calendar days (time of day ignored, month and year boundaries); the days text |
| [`sort_rule_test.dart`](test/sort_rule_test.dart) | 5 | Fewest days first; same day → A–Z; A–Z ignores upper/lower case; expired first; the input list is not changed |
| [`validators_test.dart`](test/validators_test.dart) | 9 | Name required, 40 accepted / 41 rejected; date required, today and later accepted, past rejected when adding and when editing, an expired item may keep its own date; location required and shown as a word |
| [`barcode_lookup_test.dart`](test/barcode_lookup_test.dart) | 7 | The exact Open Food Facts URL; found; status 0; product without a name; offline; server error; invalid JSON |
| [`persistence_test.dart`](test/persistence_test.dart) | 4 | Items survive a "restart"; empty storage; corrupted storage does not crash; add, update and delete are all saved |
| [`widget_test.dart`](test/widget_test.dart) | 15 | Whole screens: empty state, sorted list with the three statuses, form errors, 41-character name, adding, the four lookup cases (found, not found, spinner, offline), errors kept after a lookup, no red fields while typing a barcode, delete with Cancel and Delete, editing, no past day in the picker, renaming an expired item |

---

## 7. One thing I would improve

Scan the barcode with the camera instead of typing it (for example with `mobile_scanner`), and send a local notification on the day an item becomes *Soon*. I kept the camera out for now because the scanner plugin does not support Windows, and the app had to run on my teammate's Windows PC.

---

## 8. How the app is built

### 8.1 Folder structure

```
.
├── pubspec.yaml                  app name, Dart SDK version, the 4 packages
├── analysis_options.yaml         lint rules for `flutter analyze`
├── android/                      Android project (generated by Flutter)
│   └── app/src/main/AndroidManifest.xml   INTERNET permission, Skia renderer
├── ios/ macos/ windows/ web/     other platforms (generated by Flutter, unchanged)
├── docs/screenshots/             the screenshots in this README
├── lib/                          ALL the app code (Dart)
│   ├── main.dart                 entry point: loads saved items, starts the app
│   ├── app.dart                  MaterialApp, colors (theme), providers
│   ├── core/
│   │   ├── config/
│   │   │   └── student_rules.dart      Rules A, B, C in one place
│   │   └── utils/
│   │       └── date_utils.dart         calendar-day maths (CalendarDays)
│   ├── domain/                   pure Dart: the data and the rules, no UI
│   │   ├── pantry_item.dart            the item model + JSON
│   │   ├── storage_location.dart       Rule C: Fridge / Freezer / Pantry
│   │   ├── expiry_status.dart          requirement 1: status rule + days text
│   │   ├── pantry_sorter.dart          Rule B: sort by expiry date, then A–Z
│   │   └── item_validators.dart        requirement 3: form validation rules
│   ├── data/                     talking to the outside world
│   │   ├── pantry_repository.dart      the storage interface
│   │   ├── local_pantry_repository.dart  requirement 6: shared_preferences
│   │   └── barcode_lookup_service.dart   requirement 4: Open Food Facts
│   └── presentation/             everything the user sees
│       ├── pantry_controller.dart      holds the list, tells screens to rebuild
│       ├── screens/
│       │   ├── pantry_list_screen.dart   requirement 2 (home)
│       │   ├── item_form_screen.dart     requirements 3 + 4 (add / edit)
│       │   └── item_detail_screen.dart   requirement 5
│       └── widgets/
│           ├── pantry_item_tile.dart     one row of the list
│           ├── status_label.dart         the colored Expired / Soon / OK label
│           ├── status_filter.dart        the All / Expired / Soon / OK bar
│           ├── location_icon.dart        icon for each storage location
│           └── rules_dialog.dart         the "My rules" dialog
└── test/                         requirement 7: 51 automated tests
    ├── status_rule_test.dart
    ├── sort_rule_test.dart
    ├── validators_test.dart
    ├── barcode_lookup_test.dart
    ├── persistence_test.dart
    └── widget_test.dart
```

### 8.2 What each folder does

**`lib/` (the root files)**
- `main.dart` runs first. It opens shared_preferences, creates the `PantryController`, **loads the saved items before the first frame** (so the list never flashes empty) and starts the app.
- `app.dart` is the root widget. It puts the controller and the lookup service into `MultiProvider` so every screen can reach them, and it defines the look: a light blue-grey background, white rounded cards, a blue accent and rounded text fields.

**`lib/core/`: shared settings and helpers, used by every other folder**
- `config/student_rules.dart`: the student ID and Rules A, B and C as constants. Change a rule here and the whole app and the tests follow.
- `utils/date_utils.dart`: `CalendarDays.dateOnly()` drops the time of day, and `CalendarDays.between()` counts whole days between two dates. It works in UTC so a daylight-saving day (23 or 25 hours) never gives the wrong count.

**`lib/domain/`: the data and the rules (pure Dart, no Flutter widgets)**
This folder has no UI and no storage code, so every rule can be unit-tested directly.
- `pantry_item.dart`: `PantryItem` with `id`, `name`, `expiryDate` (always midnight), `location`, optional `barcode` and `createdAt`. It is immutable: editing creates a new item with the same `id`. `toJson()` / `fromJson()` convert it for storage.
- `storage_location.dart`: the `StorageLocation` enum (Rule C), with the word shown to the user (`label`) and `fromName()` to read the saved value back.
- `expiry_status.dart`: `ExpiryStatus` (Expired / Soon / OK), `daysLeft()`, `statusForDaysLeft()`, `statusFor()` and `daysLeftText()` ("in 3 days", "today", "2 days ago").
- `pantry_sorter.dart`: `compareByExpiryThenName()` (Rule B) and `sortPantryItems()`, which returns a sorted copy.
- `item_validators.dart`: `ItemValidators.name`, `.expiryDate` and `.location`. Each returns `null` when the value is fine, or the error message shown under the field.

**`lib/data/`: storage and the web service**
- `pantry_repository.dart`: the `PantryRepository` interface (`loadItems`, `saveItems`). The rest of the app only knows this interface, so the storage could change to a database without touching any screen.
- `local_pantry_repository.dart`: the real storage. The whole list is saved as one JSON string under the key `pocket_pantry.items.v1`. Broken data never crashes the app; it starts with an empty list instead.
- `barcode_lookup_service.dart`: `lookUp(barcode)` calls `https://world.openfoodfacts.org/api/v2/product/<barcode>.json?fields=product_name` with a 10-second timeout and returns a `sealed` `LookupResult`: `LookupFound(name)`, `LookupNotFound()` or `LookupFailed()`.

**`lib/presentation/`: what the user sees**
- `pantry_controller.dart`: `PantryController` is a `ChangeNotifier`. It holds the list, gives it back in Rule B order, computes each item's status and days left, counts items per status, and handles `add`, `update` and `delete`. After each change it calls `notifyListeners()` (screens rebuild) and then saves to the repository. "Today" comes from an injected clock, so tests can freeze the date.
- `screens/`: the three screens. Each one reads the controller with `context.watch` (rebuild on change) or `context.read` (one-off action in a button).
- `widgets/`: small reusable pieces used by the screens.

**`test/`**: the 51 tests (see [section 6](#6-how-to-run-the-tests)).

**`android/app/src/main/AndroidManifest.xml`**: two changes from the Flutter template:
1. the `INTERNET` permission, needed for the barcode lookup in release builds;
2. `EnableImpeller=false`, which draws with Skia. On the Android emulator, Impeller's OpenGL backend does not smooth the edges of rounded shapes, so pills and text fields looked jagged. Flutter warns that this switch will be removed in a later version; it works in 3.47.

### 8.3 How the pieces talk to each other

```mermaid
flowchart TD
    main["main.dart<br/>load saved items"] --> app["app.dart<br/>MultiProvider + theme"]
    app --> list["PantryListScreen"]
    list -->|tap a row| detail["ItemDetailScreen"]
    list -->|Add item| form["ItemFormScreen"]
    detail -->|Edit| form
    list & detail & form -->|watch / read| ctrl["PantryController<br/>(ChangeNotifier)"]
    form -->|Look up| lookup["BarcodeLookupService"]
    lookup -->|HTTPS| off[("Open Food Facts")]
    ctrl -->|status, sort, validate| domain["domain/<br/>expiry_status · pantry_sorter · item_validators"]
    ctrl -->|loadItems / saveItems| repo["LocalPantryRepository"]
    repo --> prefs[("shared_preferences<br/>JSON string")]
    domain --> rules["core/config/student_rules.dart"]
```

Arrows point from the code that calls to the code being called. The domain never calls the UI or the storage.

### 8.4 The main flows, step by step

**Starting the app**
1. `main()` gets `SharedPreferences`, creates `LocalPantryRepository` and `PantryController`.
2. `controller.load()` reads the JSON string and turns it into a list of `PantryItem`.
3. `runApp(PocketPantryApp(...))` shows `PantryListScreen` with the items already there.

**Showing the list**
1. `PantryListScreen.build` calls `context.watch<PantryController>()`, so it rebuilds whenever the list changes.
2. `controller.items` returns `sortPantryItems(_items)`: by expiry date, then A–Z (Rule B).
3. If the filter bar has a status chosen, only those items are kept (the order stays Rule B).
4. Each row is a `PantryItemTile` with `controller.statusOf(item)` and `controller.daysLeftOf(item)`, both computed from "today" every time, so the statuses are always current.
5. The title is `PocketPantry (${controller.count})`. With no items, `_EmptyPantry` shows *Your pantry is empty*.

**Adding an item**
1. *Add item* opens `ItemFormScreen()` with no `initial` item.
2. Each field checks itself once the user has changed it (`AutovalidateMode.onUserInteraction` on each field). *Save* calls `_formKey.currentState!.validate()`, which checks **all** fields and shows every message; if one is invalid, nothing is saved.
3. When all are valid, `_save()` builds a `PantryItem` (new `id` from the current time) and calls `controller.add(item)`.
4. The controller updates its list, calls `notifyListeners()` (the list screen rebuilds) and saves the whole list as JSON.
5. The form closes with `Navigator.pop`.

**Barcode lookup**
1. *Look up* is enabled only when the barcode field is not empty and no lookup is running.
2. `_lookUp()` sets `_lookingUp = true`: the button shows a spinner and is disabled.
3. `BarcodeLookupService.lookUp()` sends the request (10 s timeout).
4. The answer is matched with a `switch`: `LookupFound` fills the name and shows *Product found*; `LookupNotFound` shows *Product not found*; `LookupFailed` shows *No connection, try again*. The message is shown as the barcode field's `helperText`.

**Editing**
1. Detail screen → *Edit* opens `ItemFormScreen(initial: item)`, so every field starts filled.
2. The date picker starts at the item's date (or today, if the item has expired) and greys out past days.
3. `_save()` keeps the same `id` and `createdAt` and calls `controller.update(item)`.
4. The detail screen also watches the controller, so it shows the new values straight away.

**Deleting**
1. Detail screen → *Delete* opens an `AlertDialog` titled `Delete <name>?`.
2. *Cancel* returns `false` and tapping outside returns `null`: anything other than `true` removes nothing.
3. *Delete* returns `true`: `controller.delete(id)` removes and saves, then the detail screen closes.

**What is saved on the phone** (shared_preferences, key `pocket_pantry.items.v1`):

```json
[
  {
    "id": "1796239028943060",
    "name": "Nutella",
    "expiryDate": "2026-12-05T00:00:00.000",
    "location": "pantry",
    "barcode": "3017624010701",
    "createdAt": "2026-12-02T21:17:08.943074"
  }
]
```

### 8.5 Design choices and why

| Choice | Why |
|---|---|
| Rules A, B, C as constants in `student_rules.dart` | One place to read or change them; the tests use the same values |
| `domain/` has no Flutter UI code | The rules are tested with plain unit tests, fast and without a screen |
| Calendar days counted in UTC | A daylight-saving day is 23 or 25 hours; counting hours could give the wrong number of days |
| `expiryDate` always stored at midnight | Only the day matters; the time picked by mistake never changes the status |
| Status computed every time, never saved | An item becomes Soon or Expired on its own as days pass, with nothing to update |
| `PantryItem` is immutable | Editing makes a new item with the same `id`; no screen can change an item behind the controller's back |
| `PantryRepository` interface | The storage can be replaced (e.g. by a database) without changing the screens; tests use the same class with fake storage |
| Whole list saved as one JSON string | The list is small; one key is simple and works on every platform |
| `sealed class LookupResult` | The `switch` in the form must handle all three cases, or the code does not compile |
| Clock and HTTP client injected | Tests freeze "today" at 2 Dec 2026 and never use the real network |
| Each form field validates itself after it is changed | Typing a barcode does not turn the other fields red; *Save* still checks every field |
| Lookup message shown as `helperText` | It sits under the barcode field and does not move or reset the other fields' error messages |
| Expired items may keep their own date | The brief forbids past dates when adding; I also block them when editing, but an expired item's name can still be fixed |
| `Wrap` instead of `Row` for short text lines | On a narrow screen or with large text, the text moves to the next line instead of overflowing |
| Skia renderer on Android | Smooth rounded edges on the emulator (see 8.2) |
| Light theme only, standard Material widgets | Simple code that is easy to read and explain |

### 8.6 Look and feel

| Element | Value | Where |
|---|---|---|
| Background | `#EFF3F9` light blue-grey | `app.dart` `_background` |
| Accent (buttons, icons, focus) | `#1E62E6` blue | `app.dart` `_accent` |
| Text | `#0E1525` near black | `app.dart` `_text` |
| Text field outline (idle) | `#D3DAE6` light grey-blue | `app.dart` `_fieldOutline` |
| Cards | white, 20 px corners, no shadow | `app.dart` `cardTheme` |
| Text fields | white, 14 px corners | `app.dart` `inputDecorationTheme` |
| Expired / Soon / OK | `#C81E1E` red / `#B45309` amber / `#15803D` green | `widgets/status_label.dart` `statusColor()` |
| Filter bar | white capsule with a soft shadow; the chosen part is a capsule in its status color | `widgets/status_filter.dart` |
| Location icons | Fridge `kitchen_outlined`, Freezer `ac_unit`, Pantry `shelves` | `widgets/location_icon.dart` |

---

## 9. How to change things

Each recipe lists every file to touch. After any change, run `flutter analyze` and `flutter test`.

**Change the Soon threshold (Rule A)**
1. `lib/core/config/student_rules.dart`: change `soonThresholdDays` and its comment.
2. `lib/presentation/widgets/rules_dialog.dart`: update the "The last digit is …" text.
3. `test/status_rule_test.dart`: the first test checks the value; the other tests read it from `StudentRules`.

**Sort by name instead (the other Rule B)**: A–Z, same name → fewest days left first
1. `lib/domain/pantry_sorter.dart`: in `compareByExpiryThenName`, compare `name.toLowerCase()` first, then `expiryDate`, then `createdAt`. Rename the function (e.g. `compareByNameThenExpiry`) and update `sortPantryItems`.
2. `lib/core/config/student_rules.dart`: `sortOrderLabel = 'By name'`.
3. `lib/presentation/widgets/rules_dialog.dart`: the B reason text.
4. `test/sort_rule_test.dart` and the order expected in `test/widget_test.dart` (`'list: count, Rule B order and the three statuses'`).

**Replace the extra field (Rule C)**, e.g. *Price* (number ≥ 0, shown as `3.50 USD`) or *Quantity and unit*
1. `lib/domain/pantry_item.dart`: replace `location` with the new field (e.g. `final double price;`) in the constructor, `toJson`, `fromJson`, `==` and `hashCode`.
2. `lib/domain/item_validators.dart`: a new validator, e.g. `price(String? value)` that rejects empty, non-numbers and negatives.
3. `lib/presentation/screens/item_form_screen.dart`: replace the `DropdownButtonFormField` with a `TextFormField` (`keyboardType: TextInputType.numberWithOptions(decimal: true)`, `validator: ItemValidators.price`, `autovalidateMode: AutovalidateMode.onUserInteraction`) and pass the parsed value in `_save()`.
4. `lib/presentation/widgets/pantry_item_tile.dart` and `screens/item_detail_screen.dart`: show the new field instead of `location.label` (e.g. `'${price.toStringAsFixed(2)} USD'`) and replace `LocationAvatar` with another icon.
5. `lib/data/local_pantry_repository.dart`: change `storageKey` to `pocket_pantry.items.v2`, so old saved data (with `location`) is not read as the new format.
6. `lib/core/config/student_rules.dart` and `widgets/rules_dialog.dart`: the Rule C text.
7. Remove `storage_location.dart` and `location_icon.dart` if nothing uses them any more, and update the tests that create items (`test/*.dart`, the `item(...)` helpers).

**Add a new field to every item** (e.g. a note): the same steps as above, but keep `location`.

**Change the colors**: `lib/app.dart` (`_background`, `_accent`, `_text`, `_fieldOutline`) and `lib/presentation/widgets/status_label.dart` (`statusColor`). The brief requires Expired red, Soon orange or amber, OK green.

**Change a message** (e.g. *Name is required*): `lib/domain/item_validators.dart` for form errors, `lib/presentation/screens/item_form_screen.dart` (`_lookUp`) for lookup messages. The tests look for these exact texts, so update them too.

**Add a screen**: create it in `lib/presentation/screens/`, open it with `Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MyScreen()))`, and read data with `context.watch<PantryController>()`.

---

## 10. Full source code

Every file I wrote or changed, in the order the app uses them. Files generated by Flutter and left as they were (the `ios/`, `macos/`, `windows/` and `web/` folders, most of `android/`) are not included. This is a copy of the files at the time of writing; if the two ever differ, the files in the repository are the reference.

**Size:** 1,437 lines of app code in 21 files (`lib/`) and 729 lines of tests in 6 files (`test/`).

### Configuration

#### `pubspec.yaml`

The app's name, Dart SDK version and packages. Template comments removed here. (25 lines)

```yaml
name: pocket_pantry
description: "PocketPantry: track the food you have at home and what expires soon."
publish_to: 'none'

version: 1.0.0+1

environment:
  sdk: ^3.13.3

dependencies:
  flutter:
    sdk: flutter

  provider: ^6.1.5+1
  shared_preferences: ^2.5.6
  http: ^1.6.0
  intl: ^0.20.3
dev_dependencies:
  flutter_test:
    sdk: flutter

  flutter_lints: ^6.0.0
flutter:

  uses-material-design: true
```

#### `analysis_options.yaml`

Lint rules for `flutter analyze` (the recommended Flutter set). Generated platform folders are excluded. Template comments removed here. (13 lines)

```yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  exclude:
    - build/**
    - android/**
    - ios/**
    - web/**
    - windows/**
    - macos/**

linter:
  rules:
```

#### `android/app/src/main/AndroidManifest.xml`

Android settings. Changed from the template: the app label, the `INTERNET` permission (barcode lookup in release builds) and `EnableImpeller=false` (Skia, for smooth rounded edges on the emulator). (53 lines)

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Needed for the Open Food Facts barcode lookup in release builds. -->
    <uses-permission android:name="android.permission.INTERNET" />
    <application
        android:label="PocketPantry"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher">
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:taskAffinity=""
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            <!-- Specifies an Android theme to apply to this Activity as soon as
                 the Android process has started. This theme is visible to the user
                 while the Flutter UI initializes. After that, this theme continues
                 to determine the Window background behind the Flutter UI. -->
            <meta-data
              android:name="io.flutter.embedding.android.NormalTheme"
              android:resource="@style/NormalTheme"
              />
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
        <!-- Don't delete the meta-data below.
             This is used by the Flutter tool to generate GeneratedPluginRegistrant.java -->
        <meta-data
            android:name="flutterEmbedding"
            android:value="2" />
        <!-- Draw with Skia instead of Impeller. On the Android emulator,
             Impeller's OpenGL backend does not smooth the edges of rounded
             shapes, so pills and text fields look jagged. -->
        <meta-data
            android:name="io.flutter.embedding.android.EnableImpeller"
            android:value="false" />
    </application>
    <!-- Required to query activities that can process text, see:
         https://developer.android.com/training/package-visibility and
         https://developer.android.com/reference/android/content/Intent#ACTION_PROCESS_TEXT.

         In particular, this is used by the Flutter engine in io.flutter.plugin.text.ProcessTextPlugin. -->
    <queries>
        <intent>
            <action android:name="android.intent.action.PROCESS_TEXT"/>
            <data android:mimeType="text/plain"/>
        </intent>
    </queries>
</manifest>
```

### App code (`lib/`)

#### `lib/main.dart`

Entry point. Loads the saved items **before** the first frame, then starts the app with the controller and the lookup service. (24 lines)

```dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/barcode_lookup_service.dart';
import 'data/local_pantry_repository.dart';
import 'presentation/pantry_controller.dart';

/// Opens the saved pantry before the first frame, so the list never flashes
/// empty, then starts the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final controller = PantryController(repository: LocalPantryRepository(prefs));
  await controller.load();

  runApp(
    PocketPantryApp(
      controller: controller,
      lookupService: BarcodeLookupService(),
    ),
  );
}
```

#### `lib/app.dart`

Root widget: `MultiProvider` makes the controller and the lookup service available to every screen. `_theme()` defines all the colors and shapes (see section 8.6). (88 lines)

```dart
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
```

#### `lib/core/config/student_rules.dart`

Rules A, B and C from my student ID, as constants. Used by the status rule, the rules dialog and the tests. (20 lines)

```dart
/// The three personal rules of this app, worked out once from the student ID.
///
/// Every part of the app (status labels, list order, form, tests) reads
/// these values from here, so they never get out of sync.
abstract final class StudentRules {
  static const String studentId = '202400563';

  /// Rule A — Soon threshold.
  /// Last digit of the ID is 3 → the table says "3 or 8" → 5 days.
  static const int soonThresholdDays = 5;

  /// Rule B — Sort order of the list.
  /// Second-to-last digit is 6 → even → sort by expiry date
  /// (fewest days left first, same days left in A–Z name order).
  static const String sortOrderLabel = 'By expiry date';

  /// Rule C — Extra field.
  /// 2+0+2+4+0+0+5+6+3 = 22, and 22 mod 3 = 1 → Storage location.
  static const String extraFieldLabel = 'Storage location';
}
```

#### `lib/core/utils/date_utils.dart`

Whole-calendar-day maths. `between()` works in UTC so daylight-saving days never change the count. (17 lines)

```dart
/// Date helpers that work in whole calendar days.
abstract final class CalendarDays {
  /// Drops the time part: 2026-12-02 18:45 → 2026-12-02 00:00.
  static DateTime dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  /// Number of calendar days from [from] to [to] (negative if [to] is earlier).
  ///
  /// Both dates are converted to UTC midnight first. Local midnights can be
  /// 23 or 25 hours apart on daylight-saving days, which would make
  /// `Duration.inDays` round the wrong way.
  static int between(DateTime from, DateTime to) {
    final start = DateTime.utc(from.year, from.month, from.day);
    final end = DateTime.utc(to.year, to.month, to.day);
    return end.difference(start).inDays;
  }
}
```

#### `lib/domain/storage_location.dart`

Rule C: the three storage locations, the word shown for each, and `fromName()` to read the saved value. (21 lines)

```dart
/// Rule C (extra field): where the food is kept.
///
/// The user picks one value from this fixed list; the app shows it as a word.
enum StorageLocation {
  fridge('Fridge'),
  freezer('Freezer'),
  pantry('Pantry');

  const StorageLocation(this.label);

  /// The word shown in the UI, e.g. "Fridge".
  final String label;

  /// Reads the value saved by [name] (e.g. "fridge"); null if unknown.
  static StorageLocation? fromName(String? name) {
    for (final location in values) {
      if (location.name == name) return location;
    }
    return null;
  }
}
```

#### `lib/domain/pantry_item.dart`

The item model. Immutable; the expiry date is always stored at midnight; `toJson`/`fromJson` for storage; `==` compares every field. (66 lines)

```dart
import '../core/utils/date_utils.dart';
import 'storage_location.dart';

/// One food item the user has at home.
///
/// Immutable: editing an item saves a new [PantryItem] with the same [id].
class PantryItem {
  PantryItem({
    required this.id,
    required this.name,
    required DateTime expiryDate,
    required this.location,
    this.barcode,
    required this.createdAt,
  }) : expiryDate = CalendarDays.dateOnly(expiryDate);

  final String id;
  final String name;

  /// Only the calendar day matters, so the time part is always 00:00.
  final DateTime expiryDate;

  /// Rule C extra field.
  final StorageLocation location;

  /// Optional barcode used for the Open Food Facts lookup.
  final String? barcode;

  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'expiryDate': expiryDate.toIso8601String(),
    'location': location.name,
    'barcode': barcode,
    'createdAt': createdAt.toIso8601String(),
  };

  factory PantryItem.fromJson(Map<String, dynamic> json) {
    return PantryItem(
      id: json['id'] as String,
      name: json['name'] as String,
      expiryDate: DateTime.parse(json['expiryDate'] as String),
      location:
          StorageLocation.fromName(json['location'] as String?) ??
          StorageLocation.pantry,
      barcode: json['barcode'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PantryItem &&
      other.id == id &&
      other.name == name &&
      other.expiryDate == expiryDate &&
      other.location == location &&
      other.barcode == barcode &&
      other.createdAt == createdAt;

  @override
  int get hashCode =>
      Object.hash(id, name, expiryDate, location, barcode, createdAt);
}
```

#### `lib/domain/expiry_status.dart`

Requirement 1: `daysLeft`, the status rule with the Rule A threshold, and the days text shown in the list. (40 lines)

```dart
import '../core/config/student_rules.dart';
import '../core/utils/date_utils.dart';

/// Required feature 1 — the status rule.
enum ExpiryStatus {
  expired('Expired'),
  soon('Soon'),
  ok('OK');

  const ExpiryStatus(this.label);

  /// The word shown on the status label.
  final String label;
}

/// daysLeft = expiry date minus today, in calendar days.
int daysLeft(DateTime expiryDate, DateTime today) =>
    CalendarDays.between(today, expiryDate);

/// daysLeft < 0 → Expired; 0..threshold (both included) → Soon; above → OK.
ExpiryStatus statusForDaysLeft(
  int daysLeft, {
  int threshold = StudentRules.soonThresholdDays,
}) {
  if (daysLeft < 0) return ExpiryStatus.expired;
  if (daysLeft <= threshold) return ExpiryStatus.soon;
  return ExpiryStatus.ok;
}

/// Status of an expiry date as seen on [today].
ExpiryStatus statusFor(DateTime expiryDate, DateTime today) =>
    statusForDaysLeft(daysLeft(expiryDate, today));

/// Human text for the list rows: "in 3 days", "today", "2 days ago".
String daysLeftText(int daysLeft) {
  if (daysLeft == 0) return 'today';
  final count = daysLeft.abs();
  final unit = count == 1 ? 'day' : 'days';
  return daysLeft > 0 ? 'in $count $unit' : '$count $unit ago';
}
```

#### `lib/domain/pantry_sorter.dart`

Rule B: by expiry date, then A–Z (case-insensitive), then oldest entry first so the order is always the same. (22 lines)

```dart
import 'pantry_item.dart';

/// Rule B — sort by expiry date.
///
/// Fewest days left first. Items with the same days left are in A–Z name
/// order (case-insensitive, so "apple" and "Banana" sort naturally).
/// Comparing the expiry dates directly gives the same order as comparing
/// daysLeft, because every item is measured from the same "today".
int compareByExpiryThenName(PantryItem a, PantryItem b) {
  final byDate = a.expiryDate.compareTo(b.expiryDate);
  if (byDate != 0) return byDate;

  final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
  if (byName != 0) return byName;

  // Same date and same name: keep the older entry first so the order is stable.
  return a.createdAt.compareTo(b.createdAt);
}

/// Returns a new list in Rule B order; the input list is not changed.
List<PantryItem> sortPantryItems(Iterable<PantryItem> items) =>
    [...items]..sort(compareByExpiryThenName);
```

#### `lib/domain/item_validators.dart`

Requirement 3: the form rules. Each returns `null` (valid) or the message shown under the field. (44 lines)

```dart
import '../core/utils/date_utils.dart';
import 'storage_location.dart';

/// Validation rules of the add / edit form (required feature 3).
///
/// Each function returns null when the value is valid, or the message that
/// is shown next to the field.
abstract final class ItemValidators {
  static const int maxNameLength = 40;

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Name is required';
    if (text.length > maxNameLength) {
      return 'Name must be at most $maxNameLength characters '
          '(${text.length} now)';
    }
    return null;
  }

  /// The date is required and cannot be in the past.
  ///
  /// [savedDate] is the date the item already has when it is edited. An item
  /// that has already expired may keep its own date (so its name can still
  /// be fixed), but no other past date is accepted.
  static String? expiryDate(
    DateTime? value, {
    required DateTime today,
    DateTime? savedDate,
  }) {
    if (value == null) return 'Choose an expiry date';
    final isPast = CalendarDays.between(today, value) < 0;
    if (isPast && value != savedDate) {
      return 'Expiry date cannot be in the past';
    }
    return null;
  }

  /// Rule C: one of Fridge, Freezer or Pantry must be chosen.
  static String? location(StorageLocation? value) {
    if (value == null) return 'Choose where it is stored';
    return null;
  }
}
```

#### `lib/data/pantry_repository.dart`

The storage interface the rest of the app depends on. (11 lines)

```dart
import '../domain/pantry_item.dart';

/// Where the pantry items are stored.
///
/// The UI only talks to this interface, so the storage technology can change
/// (shared_preferences today, a database later) without touching the screens.
abstract interface class PantryRepository {
  Future<List<PantryItem>> loadItems();

  Future<void> saveItems(List<PantryItem> items);
}
```

#### `lib/data/local_pantry_repository.dart`

Requirement 6: saves the whole list as one JSON string in shared_preferences. Unreadable data gives an empty list, never a crash. (43 lines)

```dart
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/pantry_item.dart';
import 'pantry_repository.dart';

/// Required feature 6 — persistence.
///
/// Saves the whole list as one JSON string in shared_preferences, which
/// works on Android, iOS, macOS, Windows and the web. The data survives
/// closing and reopening the app.
class LocalPantryRepository implements PantryRepository {
  LocalPantryRepository(this._prefs);

  static const String storageKey = 'pocket_pantry.items.v1';

  final SharedPreferences _prefs;

  @override
  Future<List<PantryItem>> loadItems() async {
    final raw = _prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((entry) => PantryItem.fromJson(entry as Map<String, dynamic>))
          .toList();
    } on Object catch (error) {
      // Corrupted data should never crash the app: start with an empty list.
      debugPrint('PocketPantry: could not read saved items ($error)');
      return [];
    }
  }

  @override
  Future<void> saveItems(List<PantryItem> items) async {
    final raw = jsonEncode(items.map((item) => item.toJson()).toList());
    await _prefs.setString(storageKey, raw);
  }
}
```

#### `lib/data/barcode_lookup_service.dart`

Requirement 4: calls Open Food Facts and returns one of three results. Any network problem, timeout or bad answer becomes `LookupFailed`. (73 lines)

```dart
import 'dart:convert';

import 'package:http/http.dart' as http;

/// The three possible answers of a barcode lookup.
sealed class LookupResult {
  const LookupResult();
}

/// The product exists and has a name.
final class LookupFound extends LookupResult {
  const LookupFound(this.productName);
  final String productName;
}

/// The service answered, but there is no such product (status 0 or no name).
final class LookupNotFound extends LookupResult {
  const LookupNotFound();
}

/// No internet, timeout, server error or unreadable answer.
final class LookupFailed extends LookupResult {
  const LookupFailed();
}

/// Required feature 4 — barcode lookup with the Open Food Facts web service.
class BarcodeLookupService {
  BarcodeLookupService({http.Client? client, this.timeout = _defaultTimeout})
    : _client = client ?? http.Client();

  static const Duration _defaultTimeout = Duration(seconds: 10);

  final http.Client _client;
  final Duration timeout;

  /// `https://world.openfoodfacts.org/api/v2/product/<barcode>.json?fields=product_name`
  static Uri urlFor(String barcode) => Uri.https(
    'world.openfoodfacts.org',
    '/api/v2/product/$barcode.json',
    {'fields': 'product_name'},
  );

  Future<LookupResult> lookUp(String barcode) async {
    try {
      final response = await _client
          .get(
            urlFor(barcode.trim()),
            // Open Food Facts asks apps to identify themselves.
            headers: const {'User-Agent': 'PocketPantry/1.0 (student project)'},
          )
          .timeout(timeout);

      // Unknown products come back as 404 with {"status": 0}.
      if (response.statusCode != 200 && response.statusCode != 404) {
        return const LookupFailed();
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final product = body['product'];
      final name = product is Map<String, dynamic>
          ? (product['product_name'] as String?)?.trim()
          : null;

      if (body['status'] == 0 || name == null || name.isEmpty) {
        return const LookupNotFound();
      }
      return LookupFound(name);
    } on Object {
      // SocketException, ClientException, TimeoutException, FormatException…
      return const LookupFailed();
    }
  }
}
```

#### `lib/presentation/pantry_controller.dart`

The app's state. Holds the list, returns it in Rule B order, computes status and days left from an injected clock, counts per status, and saves after every add, update and delete. (68 lines)

```dart
import 'package:flutter/foundation.dart';

import '../data/pantry_repository.dart';
import '../domain/expiry_status.dart';
import '../domain/pantry_item.dart';
import '../domain/pantry_sorter.dart';

/// Holds the pantry list for the whole app and keeps it saved.
///
/// Screens read it with `context.watch<PantryController>()` and rebuild
/// automatically when [notifyListeners] is called.
class PantryController extends ChangeNotifier {
  PantryController({required this.repository, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final PantryRepository repository;
  final DateTime Function() _clock;

  List<PantryItem> _items = const [];

  /// "Today" for the status rule. Injected so tests can freeze the date.
  DateTime get today => _clock();

  /// All items in Rule B order (by expiry date, then A–Z).
  List<PantryItem> get items => sortPantryItems(_items);

  int get count => _items.length;

  PantryItem? findById(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  ExpiryStatus statusOf(PantryItem item) => statusFor(item.expiryDate, today);

  int daysLeftOf(PantryItem item) => daysLeft(item.expiryDate, today);

  /// How many items have each status (for the filter bar).
  Map<ExpiryStatus, int> get statusCounts {
    final counts = {for (final status in ExpiryStatus.values) status: 0};
    for (final item in _items) {
      final status = statusOf(item);
      counts[status] = counts[status]! + 1;
    }
    return counts;
  }

  Future<void> load() async {
    _items = await repository.loadItems();
    notifyListeners();
  }

  Future<void> add(PantryItem item) => _save([..._items, item]);

  Future<void> update(PantryItem item) =>
      _save([for (final old in _items) old.id == item.id ? item : old]);

  Future<void> delete(String id) =>
      _save(_items.where((item) => item.id != id).toList());

  Future<void> _save(List<PantryItem> next) async {
    _items = next;
    notifyListeners(); // update the UI right away…
    await repository.saveItems(next); // …then write to storage.
  }
}
```

#### `lib/presentation/screens/pantry_list_screen.dart`

Requirement 2, the home screen: title with the count, the filter bar, the sorted list, the empty state and the Add item button. (143 lines)

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/expiry_status.dart';
import '../../domain/pantry_item.dart';
import '../pantry_controller.dart';
import '../widgets/pantry_item_tile.dart';
import '../widgets/rules_dialog.dart';
import '../widgets/status_filter.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';

/// Required feature 2: the list screen (home).
class PantryListScreen extends StatefulWidget {
  const PantryListScreen({super.key});

  @override
  State<PantryListScreen> createState() => _PantryListScreenState();
}

class _PantryListScreenState extends State<PantryListScreen> {
  /// The status filter. Null means "All".
  ExpiryStatus? _filter;

  void _openAdd() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ItemFormScreen()));
  }

  void _openDetail(PantryItem item) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item)));
  }

  void _showRules() {
    showDialog<void>(context: context, builder: (_) => const RulesDialog());
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PantryController>();
    final items = controller.items; // already in Rule B order

    return Scaffold(
      appBar: AppBar(
        title: Text('PocketPantry (${controller.count})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'My rules',
            onPressed: _showRules,
          ),
        ],
      ),
      body: items.isEmpty
          ? const _EmptyPantry()
          : _buildList(controller, items),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAdd,
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
    );
  }

  Widget _buildList(PantryController controller, List<PantryItem> items) {
    final visible = _filter == null
        ? items
        : items.where((item) => controller.statusOf(item) == _filter).toList();

    return Column(
      children: [
        StatusFilter(
          selected: _filter,
          counts: controller.statusCounts,
          total: controller.count,
          onChanged: (status) => setState(() => _filter = status),
        ),
        Expanded(
          child: visible.isEmpty
              ? Center(
                  child: Text(
                    'No ${_filter!.label} items',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              : ListView.builder(
                  // Room at the bottom so the last row is not hidden by the
                  // Add item button.
                  padding: const EdgeInsets.only(top: 4, bottom: 88),
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final item = visible[index];
                    return PantryItemTile(
                      item: item,
                      status: controller.statusOf(item),
                      daysLeft: controller.daysLeftOf(item),
                      onTap: () => _openDetail(item),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Shown when there are no items at all.
class _EmptyPantry extends StatelessWidget {
  const _EmptyPantry();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: theme.colorScheme.primaryContainer,
              foregroundColor: theme.colorScheme.onPrimaryContainer,
              child: const Icon(Icons.kitchen_outlined, size: 48),
            ),
            const SizedBox(height: 24),
            Text('Your pantry is empty', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Tap "Add item" to add the food you have at home.',
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
```

#### `lib/presentation/screens/item_form_screen.dart`

Requirements 3 and 4: the add / edit form (barcode + Look up, name, expiry date picker, storage location, Save). `initial` is null when adding. (252 lines)

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/utils/date_utils.dart';
import '../../data/barcode_lookup_service.dart';
import '../../domain/item_validators.dart';
import '../../domain/pantry_item.dart';
import '../../domain/storage_location.dart';
import '../pantry_controller.dart';
import '../widgets/location_icon.dart';

/// Required features 3 and 4: the add / edit form with the barcode lookup.
///
/// [initial] is null when adding a new item, or the item being edited.
class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, this.initial});

  final PantryItem? initial;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _barcodeController = TextEditingController(
    text: widget.initial?.barcode,
  );
  late final _nameController = TextEditingController(
    text: widget.initial?.name,
  );
  late DateTime? _expiryDate = widget.initial?.expiryDate;
  late StorageLocation? _location = widget.initial?.location;

  bool _lookingUp = false;
  String? _lookupMessage;

  bool get _isAdding => widget.initial == null;

  DateTime get _today =>
      CalendarDays.dateOnly(context.read<PantryController>().today);

  @override
  void dispose() {
    _barcodeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  /// Asks Open Food Facts for the product name of the typed barcode.
  Future<void> _lookUp() async {
    setState(() {
      _lookingUp = true; // shows the spinner and disables the button
      _lookupMessage = null;
    });

    final result = await context.read<BarcodeLookupService>().lookUp(
      _barcodeController.text,
    );
    if (!mounted) return;

    setState(() {
      _lookingUp = false;
      switch (result) {
        case LookupFound(:final productName):
          _nameController.text = productName;
          _lookupMessage = 'Product found';
        case LookupNotFound():
          _lookupMessage = 'Product not found';
        case LookupFailed():
          _lookupMessage = 'No connection, try again';
      }
    });
  }

  Future<void> _pickDate(FormFieldState<DateTime> field) async {
    final today = _today;
    final current = field.value;
    final picked = await showDatePicker(
      context: context,
      // An expired item opens the calendar on today, the first day allowed.
      initialDate: current == null || current.isBefore(today) ? today : current,
      firstDate: today, // past days are greyed out
      lastDate: DateTime(today.year + 10),
    );
    if (picked != null) {
      field.didChange(picked);
      _expiryDate = picked;
    }
  }

  Future<void> _save() async {
    // Nothing is saved until every field is valid.
    if (!_formKey.currentState!.validate()) return;

    final controller = context.read<PantryController>();
    final barcode = _barcodeController.text.trim();
    final item = PantryItem(
      id:
          widget.initial?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      expiryDate: _expiryDate!,
      location: _location!,
      barcode: barcode.isEmpty ? null : barcode,
      createdAt: widget.initial?.createdAt ?? DateTime.now(),
    );

    if (_isAdding) {
      await controller.add(item);
    } else {
      await controller.update(item);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final canLookUp = !_lookingUp && _barcodeController.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(_isAdding ? 'New item' : 'Edit item')),
      // Each field checks itself once the user has changed it, so typing a
      // barcode does not mark the other fields red. Save checks them all.
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Barcode (optional) + Look up.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _barcodeController,
                    decoration: InputDecoration(
                      labelText: 'Barcode (optional)',
                      prefixIcon: const Icon(Icons.qr_code),
                      // "Product found", "Product not found" or
                      // "No connection, try again", under the field.
                      helperText: _lookupMessage,
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() => _lookupMessage = null),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.tonal(
                  onPressed: canLookUp ? _lookUp : null,
                  // Same height and corners as the text field next to it.
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _lookingUp
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Look up'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Name: required, at most 40 characters.
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.label_outline),
              ),
              maxLength: ItemValidators.maxNameLength,
              // Typing past 40 is allowed, so the error can explain the limit.
              maxLengthEnforcement: MaxLengthEnforcement.none,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: ItemValidators.name,
            ),
            const SizedBox(height: 8),

            // Expiry date: chosen with the date picker.
            FormField<DateTime>(
              initialValue: _expiryDate,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) => ItemValidators.expiryDate(
                value,
                today: _today,
                savedDate: widget.initial?.expiryDate,
              ),
              builder: (field) => InkWell(
                onTap: () => _pickDate(field),
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Expiry date',
                    errorText: field.errorText,
                    prefixIcon: const Icon(Icons.event_outlined),
                  ),
                  isEmpty: field.value == null,
                  child: Text(
                    field.value == null
                        ? ''
                        : DateFormat.yMMMd().format(field.value!),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Rule C: storage location, chosen from a list.
            DropdownButtonFormField<StorageLocation>(
              initialValue: _location,
              decoration: const InputDecoration(labelText: 'Storage location'),
              items: [
                for (final location in StorageLocation.values)
                  DropdownMenuItem(
                    value: location,
                    child: Row(
                      children: [
                        Icon(locationIcon(location)),
                        const SizedBox(width: 12),
                        Text(location.label),
                      ],
                    ),
                  ),
              ],
              onChanged: (value) => _location = value,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: ItemValidators.location,
            ),
            const SizedBox(height: 32),

            FilledButton.icon(
              onPressed: _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              icon: const Icon(Icons.check),
              label: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
```

#### `lib/presentation/screens/item_detail_screen.dart`

Requirement 5: every field of one item, Edit, and Delete with the confirmation dialog. Watches the controller, so it shows edits at once. (175 lines)

```dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../domain/expiry_status.dart';
import '../../domain/pantry_item.dart';
import '../pantry_controller.dart';
import '../widgets/location_icon.dart';
import '../widgets/status_label.dart';
import 'item_form_screen.dart';

/// Required feature 5: the detail screen with all fields, Edit and Delete.
class ItemDetailScreen extends StatelessWidget {
  const ItemDetailScreen({super.key, required this.item});

  /// The item that was tapped in the list.
  final PantryItem item;

  Future<void> _confirmDelete(BuildContext context, PantryItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${item.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    // Cancel (or a tap outside the dialog) removes nothing.
    if (confirmed != true || !context.mounted) return;

    await context.read<PantryController>().delete(item.id);
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PantryController>();
    // After an edit, show the saved version of the item.
    final current = controller.findById(item.id) ?? item;
    final status = controller.statusOf(current);
    final days = controller.daysLeftOf(current);
    final dateFormat = DateFormat.yMMMd();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header: name, status and days left.
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  LocationAvatar(location: current.location, radius: 30),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(current.name, style: theme.textTheme.titleLarge),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            StatusLabel(status: status),
                            Text(daysLeftText(days)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // The other fields, one per line.
          Card(
            child: Column(
              children: [
                _Field(
                  icon: Icons.event_outlined,
                  label: 'Expiry date',
                  value: dateFormat.format(current.expiryDate),
                ),
                _Field(
                  icon: locationIcon(current.location),
                  label: 'Storage location',
                  value: current.location.label,
                ),
                _Field(
                  icon: Icons.qr_code,
                  label: 'Barcode',
                  value: current.barcode ?? 'None',
                ),
                _Field(
                  icon: Icons.schedule_outlined,
                  label: 'Added on',
                  value: dateFormat.format(current.createdAt),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ItemFormScreen(initial: current),
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _confirmDelete(context, current),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    foregroundColor: theme.colorScheme.error,
                    side: BorderSide(
                      color: theme.colorScheme.error.withValues(alpha: 0.4),
                    ),
                  ),
                  icon: const Icon(Icons.delete),
                  label: const Text('Delete'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One field of the detail screen: an icon, the value and its label.
class _Field extends StatelessWidget {
  const _Field({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(value),
      subtitle: Text(label),
    );
  }
}
```

#### `lib/presentation/widgets/pantry_item_tile.dart`

One row of the list: location icon, name, days text, location word and status label. (52 lines)

```dart
import 'package:flutter/material.dart';

import '../../domain/expiry_status.dart';
import '../../domain/pantry_item.dart';
import 'location_icon.dart';
import 'status_label.dart';

/// One row of the list: location icon, name, days text, storage location
/// and the status label.
class PantryItemTile extends StatelessWidget {
  const PantryItemTile({
    super.key,
    required this.item,
    required this.status,
    required this.daysLeft,
    required this.onTap,
  });

  final PantryItem item;
  final ExpiryStatus status;
  final int daysLeft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      clipBehavior: Clip.antiAlias, // keeps the tap ripple inside the corners
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(12, 6, 16, 6),
        leading: LocationAvatar(location: item.location),
        title: Text(
          item.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        // Wrap (not Row): on a narrow screen the text moves to a new line
        // instead of overflowing.
        subtitle: Wrap(
          children: [
            Text(daysLeftText(daysLeft)),
            Text('  ·  ', style: TextStyle(color: muted)),
            Text(item.location.label),
          ],
        ),
        trailing: StatusLabel(status: status),
        onTap: onTap,
      ),
    );
  }
}
```

#### `lib/presentation/widgets/status_label.dart`

The colored status pill and `statusColor()` (Expired red, Soon amber, OK green). (36 lines)

```dart
import 'package:flutter/material.dart';

import '../../domain/expiry_status.dart';

/// The status label of a row: Expired in red, Soon in amber, OK in green.
class StatusLabel extends StatelessWidget {
  const StatusLabel({super.key, required this.status});

  final ExpiryStatus status;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// Expired red, Soon amber, OK green.
Color statusColor(ExpiryStatus status) {
  return switch (status) {
    ExpiryStatus.expired => const Color(0xFFC81E1E),
    ExpiryStatus.soon => const Color(0xFFB45309),
    ExpiryStatus.ok => const Color(0xFF15803D),
  };
}
```

#### `lib/presentation/widgets/status_filter.dart`

The All / Expired / Soon / OK bar with counts. The chosen part becomes a capsule in its status color. (125 lines)

```dart
import 'package:flutter/material.dart';

import '../../domain/expiry_status.dart';
import 'status_label.dart';

/// The filter bar above the list: All, Expired, Soon and OK, each with its
/// count. Tapping one shows only those items; the order always stays Rule B.
class StatusFilter extends StatelessWidget {
  const StatusFilter({
    super.key,
    required this.selected,
    required this.counts,
    required this.total,
    required this.onChanged,
  });

  /// The chosen status, or null for "All".
  final ExpiryStatus? selected;
  final Map<ExpiryStatus, int> counts;
  final int total;
  final ValueChanged<ExpiryStatus?> onChanged;

  @override
  Widget build(BuildContext context) {
    // A white capsule with a soft shadow. Bar and pills are both
    // StadiumBorder (fully round ends), so with the 5 px padding their
    // curves follow each other and the white gap is even all around.
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(5),
      decoration: const ShapeDecoration(
        color: Colors.white,
        shape: StadiumBorder(),
        shadows: [
          BoxShadow(
            color: Color(0x141B2A4A),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _FilterButton(
              label: 'All',
              count: total,
              color: Theme.of(context).colorScheme.primary,
              selected: selected == null,
              onTap: () => onChanged(null),
            ),
          ),
          for (final status in ExpiryStatus.values)
            Expanded(
              child: _FilterButton(
                label: status.label,
                count: counts[status] ?? 0,
                color: statusColor(status),
                selected: selected == status,
                onTap: () => onChanged(status),
              ),
            ),
        ],
      ),
    );
  }
}

/// One choice of the bar: the count above the label. The chosen one is a
/// colored pill with white text; the color slides in smoothly.
class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.label,
    required this.count,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque, // the whole pill is tappable
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: ShapeDecoration(
            color: selected ? color : Colors.transparent,
            shape: const StadiumBorder(),
          ),
          child: Column(
            children: [
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: selected ? Colors.white : color,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

#### `lib/presentation/widgets/location_icon.dart`

The icon for each storage location and the round `LocationAvatar` badge. (31 lines)

```dart
import 'package:flutter/material.dart';

import '../../domain/storage_location.dart';

/// The icon shown next to each storage location (Rule C).
IconData locationIcon(StorageLocation location) {
  return switch (location) {
    StorageLocation.fridge => Icons.kitchen_outlined,
    StorageLocation.freezer => Icons.ac_unit,
    StorageLocation.pantry => Icons.shelves,
  };
}

/// A round badge with the location icon, used in the list and detail screen.
class LocationAvatar extends StatelessWidget {
  const LocationAvatar({super.key, required this.location, this.radius = 22});

  final StorageLocation location;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return CircleAvatar(
      radius: radius,
      backgroundColor: accent.withValues(alpha: 0.10),
      foregroundColor: accent,
      child: Icon(locationIcon(location), size: radius),
    );
  }
}
```

#### `lib/presentation/widgets/rules_dialog.dart`

The "My rules" dialog opened from the ⓘ button. (86 lines)

```dart
import 'package:flutter/material.dart';

import '../../core/config/student_rules.dart';

/// "My rules": the three rules this app follows, worked out from the
/// student ID. Opened with the info button on the list screen.
class RulesDialog extends StatelessWidget {
  const RulesDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(Icons.info_outline),
      title: const Text('My rules'),
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Student ID ${StudentRules.studentId}'),
          SizedBox(height: 16),
          _Rule(
            letter: 'A',
            title: 'Soon threshold: ${StudentRules.soonThresholdDays} days',
            reason: 'The last digit is 3.',
          ),
          _Rule(
            letter: 'B',
            title: 'Sort order: ${StudentRules.sortOrderLabel}',
            reason:
                'The second-to-last digit is 6 (even). Same days left: A–Z.',
          ),
          _Rule(
            letter: 'C',
            title: 'Extra field: ${StudentRules.extraFieldLabel}',
            reason: 'The digits add up to 22, and 22 mod 3 = 1.',
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ],
    );
  }
}

/// One rule: its letter in a circle, the value and how I got it.
class _Rule extends StatelessWidget {
  const _Rule({
    required this.letter,
    required this.title,
    required this.reason,
  });

  final String letter;
  final String title;
  final String reason;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(radius: 14, child: Text(letter)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(reason),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

### Tests (`test/`)

#### `test/status_rule_test.dart`

Requirement 7: the status rule with −1, 0, the threshold and threshold + 1, calendar-day counting and the days text. (71 lines)

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/core/config/student_rules.dart';
import 'package:pocket_pantry/domain/expiry_status.dart';

void main() {
  // Rule A for ID 202400563: last digit 3 → Soon threshold = 5 days.
  const threshold = StudentRules.soonThresholdDays;
  final today = DateTime(2026, 12, 2);

  test('the Soon threshold from the student ID is 5 days', () {
    expect(threshold, 5);
  });

  group('status rule (daysLeft → status)', () {
    test('-1 day → Expired', () {
      expect(statusForDaysLeft(-1), ExpiryStatus.expired);
    });

    test('0 days (expires today) → Soon', () {
      expect(statusForDaysLeft(0), ExpiryStatus.soon);
    });

    test('threshold ($threshold days) → Soon', () {
      expect(statusForDaysLeft(threshold), ExpiryStatus.soon);
    });

    test('threshold + 1 (${threshold + 1} days) → OK', () {
      expect(statusForDaysLeft(threshold + 1), ExpiryStatus.ok);
    });

    test('far past and far future', () {
      expect(statusForDaysLeft(-30), ExpiryStatus.expired);
      expect(statusForDaysLeft(365), ExpiryStatus.ok);
    });
  });

  group('daysLeft counts calendar days, not hours', () {
    test('expiry dates around today', () {
      expect(daysLeft(DateTime(2026, 12, 1), today), -1);
      expect(daysLeft(DateTime(2026, 12, 2), today), 0);
      expect(daysLeft(DateTime(2026, 12, 7), today), 5);
      expect(daysLeft(DateTime(2026, 12, 8), today), 6);
    });

    test('the time of day does not matter', () {
      final lateToday = DateTime(2026, 12, 2, 23, 59);
      expect(daysLeft(DateTime(2026, 12, 3), lateToday), 1);
    });

    test('works across month and year boundaries', () {
      expect(daysLeft(DateTime(2027, 1, 1), DateTime(2026, 12, 31)), 1);
    });

    test('statusFor combines both steps', () {
      expect(statusFor(DateTime(2026, 12, 1), today), ExpiryStatus.expired);
      expect(statusFor(DateTime(2026, 12, 2), today), ExpiryStatus.soon);
      expect(statusFor(DateTime(2026, 12, 7), today), ExpiryStatus.soon);
      expect(statusFor(DateTime(2026, 12, 8), today), ExpiryStatus.ok);
    });
  });

  group('days text', () {
    test('future, today and past', () {
      expect(daysLeftText(3), 'in 3 days');
      expect(daysLeftText(1), 'in 1 day');
      expect(daysLeftText(0), 'today');
      expect(daysLeftText(-1), '1 day ago');
      expect(daysLeftText(-2), '2 days ago');
    });
  });
}
```

#### `test/sort_rule_test.dart`

Requirement 7: Rule B order and its A–Z tie-break. (69 lines)

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/domain/pantry_item.dart';
import 'package:pocket_pantry/domain/pantry_sorter.dart';
import 'package:pocket_pantry/domain/storage_location.dart';

PantryItem item(String name, DateTime expiry, {int createdOrder = 0}) =>
    PantryItem(
      id: '$name-$createdOrder',
      name: name,
      expiryDate: expiry,
      location: StorageLocation.fridge,
      createdAt: DateTime(2026, 1, 1).add(Duration(minutes: createdOrder)),
    );

List<String> names(List<PantryItem> items) => [for (final i in items) i.name];

void main() {
  // Rule B for ID 202400563: second-to-last digit 6 (even) → by expiry date.
  group('sort rule: by expiry date, tie-break A–Z', () {
    test('fewest days left first', () {
      final sorted = sortPantryItems([
        item('Rice', DateTime(2027, 3, 1)),
        item('Milk', DateTime(2026, 12, 3)),
        item('Bread', DateTime(2026, 11, 30)),
        item('Eggs', DateTime(2026, 12, 10)),
      ]);
      expect(names(sorted), ['Bread', 'Milk', 'Eggs', 'Rice']);
    });

    test('same days left → A–Z by name (tie-break)', () {
      final sameDay = DateTime(2026, 12, 5);
      final sorted = sortPantryItems([
        item('Yogurt', sameDay),
        item('Cheese', sameDay),
        item('Apples', DateTime(2026, 12, 9)),
        item('Butter', sameDay),
      ]);
      expect(names(sorted), ['Butter', 'Cheese', 'Yogurt', 'Apples']);
    });

    test('the A–Z tie-break ignores upper/lower case', () {
      final sameDay = DateTime(2026, 12, 5);
      final sorted = sortPantryItems([
        item('banana', sameDay),
        item('Apple', sameDay),
        item('cherry', sameDay),
      ]);
      expect(names(sorted), ['Apple', 'banana', 'cherry']);
    });

    test('expired items come before today and future items', () {
      final sorted = sortPantryItems([
        item('Today', DateTime(2026, 12, 2)),
        item('Future', DateTime(2026, 12, 20)),
        item('Expired', DateTime(2026, 11, 25)),
      ]);
      expect(names(sorted), ['Expired', 'Today', 'Future']);
    });

    test('does not change the original list', () {
      final original = [
        item('B', DateTime(2026, 12, 9)),
        item('A', DateTime(2026, 12, 1)),
      ];
      sortPantryItems(original);
      expect(names(original), ['B', 'A']);
    });
  });
}
```

#### `test/validators_test.dart`

The form rules: name, expiry date (adding and editing) and storage location. (80 lines)

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/domain/item_validators.dart';
import 'package:pocket_pantry/domain/storage_location.dart';

void main() {
  final today = DateTime(2026, 12, 2);

  group('name', () {
    test('is required', () {
      expect(ItemValidators.name(''), 'Name is required');
      expect(ItemValidators.name('   '), 'Name is required');
      expect(ItemValidators.name(null), 'Name is required');
    });

    test('accepts 40 characters, rejects 41', () {
      expect(ItemValidators.name('a' * 40), isNull);
      expect(ItemValidators.name('a' * 41), contains('at most 40'));
    });
  });

  group('expiry date', () {
    test('is required', () {
      expect(
        ItemValidators.expiryDate(null, today: today),
        'Choose an expiry date',
      );
    });

    test('today and later are accepted', () {
      expect(ItemValidators.expiryDate(today, today: today), isNull);
      expect(
        ItemValidators.expiryDate(DateTime(2026, 12, 9), today: today),
        isNull,
      );
    });

    test('cannot be in the past when adding', () {
      expect(
        ItemValidators.expiryDate(DateTime(2026, 12, 1), today: today),
        'Expiry date cannot be in the past',
      );
    });

    test('cannot be changed to a past date when editing', () {
      expect(
        ItemValidators.expiryDate(
          DateTime(2026, 11, 25),
          today: today,
          savedDate: DateTime(2026, 12, 9),
        ),
        'Expiry date cannot be in the past',
      );
    });

    test('an expired item may keep its own date when edited', () {
      final saved = DateTime(2026, 11, 20);
      expect(
        ItemValidators.expiryDate(saved, today: today, savedDate: saved),
        isNull,
      );
    });
  });

  group('storage location (Rule C)', () {
    test('must be chosen from the list', () {
      expect(ItemValidators.location(null), isNotNull);
      for (final location in StorageLocation.values) {
        expect(ItemValidators.location(location), isNull);
      }
    });

    test('is shown as the word', () {
      expect(StorageLocation.values.map((l) => l.label), [
        'Fridge',
        'Freezer',
        'Pantry',
      ]);
    });
  });
}
```

#### `test/barcode_lookup_test.dart`

The lookup service against a fake server (`MockClient`): URL, found, not found and every kind of failure. (85 lines)

```dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocket_pantry/data/barcode_lookup_service.dart';

/// A fake web service that always answers [status] with [body].
BarcodeLookupService serviceAnswering(int status, Object body) =>
    BarcodeLookupService(
      client: MockClient(
        (request) async => http.Response(jsonEncode(body), status),
      ),
    );

void main() {
  test('calls the Open Food Facts URL from the brief', () async {
    late Uri calledUrl;
    final service = BarcodeLookupService(
      client: MockClient((request) async {
        calledUrl = request.url;
        return http.Response(
          '{"status":1,"product":{"product_name":"X"}}',
          200,
        );
      }),
    );

    await service.lookUp('3017624010701');

    expect(
      calledUrl.toString(),
      'https://world.openfoodfacts.org/api/v2/product/3017624010701.json'
      '?fields=product_name',
    );
  });

  test('found → returns the product name', () async {
    final service = serviceAnswering(200, {
      'status': 1,
      'product': {'product_name': 'Nutella'},
    });
    final result = await service.lookUp('3017624010701');
    expect(result, isA<LookupFound>());
    expect((result as LookupFound).productName, 'Nutella');
  });

  test('status 0 → not found', () async {
    final service = serviceAnswering(404, {
      'status': 0,
      'status_verbose': 'product not found',
    });
    expect(await service.lookUp('0000000000000'), isA<LookupNotFound>());
  });

  test('product without a name → not found', () async {
    final service = serviceAnswering(200, {
      'status': 1,
      'product': {'product_name': ''},
    });
    expect(await service.lookUp('123'), isA<LookupNotFound>());
  });

  test('no internet → failed (No connection, try again)', () async {
    final service = BarcodeLookupService(
      client: MockClient(
        (request) async => throw const SocketException('offline'),
      ),
    );
    expect(await service.lookUp('3017624010701'), isA<LookupFailed>());
  });

  test('server error → failed', () async {
    final service = serviceAnswering(500, {'error': 'boom'});
    expect(await service.lookUp('3017624010701'), isA<LookupFailed>());
  });

  test('invalid JSON → failed', () async {
    final service = BarcodeLookupService(
      client: MockClient((request) async => http.Response('<html>', 200)),
    );
    expect(await service.lookUp('3017624010701'), isA<LookupFailed>());
  });
}
```

#### `test/persistence_test.dart`

Saving and loading: restart, empty storage, corrupted storage, and add/update/delete through the controller. (74 lines)

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/data/local_pantry_repository.dart';
import 'package:pocket_pantry/domain/pantry_item.dart';
import 'package:pocket_pantry/domain/storage_location.dart';
import 'package:pocket_pantry/presentation/pantry_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

PantryItem milk() => PantryItem(
  id: 'milk-1',
  name: 'Milk',
  expiryDate: DateTime(2026, 12, 4),
  location: StorageLocation.fridge,
  barcode: '3017624010701',
  createdAt: DateTime(2026, 12, 2, 10),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('items survive a "restart" (new repository, same storage)', () async {
    final prefs = await SharedPreferences.getInstance();
    await LocalPantryRepository(prefs).saveItems([milk()]);

    // A brand-new repository simulates reopening the app.
    final reloaded = await LocalPantryRepository(prefs).loadItems();

    expect(reloaded, [milk()]);
    expect(reloaded.single.location, StorageLocation.fridge);
  });

  test('empty storage → empty list', () async {
    final prefs = await SharedPreferences.getInstance();
    expect(await LocalPantryRepository(prefs).loadItems(), isEmpty);
  });

  test('corrupted storage does not crash the app', () async {
    SharedPreferences.setMockInitialValues({
      LocalPantryRepository.storageKey: 'not json',
    });
    final prefs = await SharedPreferences.getInstance();
    expect(await LocalPantryRepository(prefs).loadItems(), isEmpty);
  });

  test('controller add, update and delete are saved', () async {
    final prefs = await SharedPreferences.getInstance();
    final repository = LocalPantryRepository(prefs);
    final controller = PantryController(
      repository: repository,
      clock: () => DateTime(2026, 12, 2),
    );
    await controller.load();

    await controller.add(milk());
    expect((await repository.loadItems()).single.name, 'Milk');

    await controller.update(
      PantryItem(
        id: 'milk-1',
        name: 'Oat milk',
        expiryDate: DateTime(2026, 12, 9),
        location: StorageLocation.pantry,
        createdAt: milk().createdAt,
      ),
    );
    final updated = (await repository.loadItems()).single;
    expect(updated.name, 'Oat milk');
    expect(updated.location, StorageLocation.pantry);
    expect(updated.barcode, isNull);

    await controller.delete('milk-1');
    expect(await repository.loadItems(), isEmpty);
    expect(controller.count, 0);
  });
}
```

#### `test/widget_test.dart`

Whole screens driven like a user: tap, type, pick a date. "Today" is 2 Dec 2026, storage is in memory, the web service is fake. (350 lines)

```dart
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

/// Starts the app on a phone-sized screen, with a frozen "today",
/// fake storage and a fake web service.
Future<PantryController> startApp(
  WidgetTester tester, {
  List<PantryItem> items = const [],
  http.Client? server,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final repository = LocalPantryRepository(prefs);
  await repository.saveItems(items);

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
```

