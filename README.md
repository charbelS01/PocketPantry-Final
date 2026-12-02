# PocketPantry

**Charbel Tanios Salloum, Student ID 202400563**
GIN528 Mobile Programming · Final Exam Part 1 (take-home) · Fall 2026/2027

PocketPantry records the food you have at home and shows what expires soon, so you use it in time.

## My three rules

| Rule | How I got it from my ID `202400563` | Value |
|---|---|---|
| **A. Soon threshold** | The last digit is **3** → the table column "3 or 8" | **5 days** |
| **B. Sort order** | The second-to-last digit is **6**, which is even | **By expiry date**: fewest days left first; same days left → A–Z by name |
| **C. Extra field** | 2+0+2+4+0+0+5+6+3 = **22**; 22 ÷ 3 = 7 remainder **1** | **Storage location**: Fridge, Freezer or Pantry, chosen from a list, shown as the word |

So the status is: `daysLeft < 0` → **Expired**, `0 … 5` → **Soon**, `> 5` → **OK**.
All three rules are in [`lib/core/config/student_rules.dart`](lib/core/config/student_rules.dart), and the ⓘ button in the app shows them.

## Framework and why

**Flutter 3.47.3 (Dart 3.13.3)**, with standard Material 3 widgets.

- One codebase runs on Android (the APK), iOS, macOS and Windows, so the same code also runs on my teammate's Windows PC.
- Material 3 already has every widget the brief needs: list, form fields with error messages, date picker, dropdown, dialog.
- Hot reload made trying changes fast, and `flutter_test` covers both unit tests and widget tests.

Packages: `provider` (sharing the list between screens), `shared_preferences` (saving the items on the phone), `http` (Open Food Facts lookup), `intl` (date format).

## How to run the app

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.47 or newer.

```bash
git clone https://github.com/charbelS01/PocketPantry-Final.git
cd PocketPantry-Final
flutter pub get
flutter run
```

- **Android:** start an emulator or plug in a phone first. With several devices, use `flutter devices` and then `flutter run -d <device id>`.
- **APK:** `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk`
- **Windows / macOS:** `flutter run -d windows` or `flutter run -d macos`

Test barcodes: `3017624010701` → *Nutella* (found), `0000000000017` → *Product not found*.

## How to run the tests

```bash
flutter test
```

54 tests in [`test/`](test), all passing:

- **Status rule:** daysLeft −1 → Expired, 0 → Soon, 5 (threshold) → Soon, 6 (threshold + 1) → OK.
- **Sort rule:** fewest days left first; the same day is sorted A–Z (tie-break).
- **Also covered:** form validation, the barcode lookup (found, not found, no connection), saving after a restart, and the screens themselves (add, edit, delete, a double tap on Save).

## Screenshots

| Empty list | List (three statuses, Rule B order) | Filter: Soon |
|---|---|---|
| <img src="docs/screenshots/empty.png" alt="Empty list" width="240"> | <img src="docs/screenshots/list.png" alt="List" width="240"> | <img src="docs/screenshots/filter_soon.png" alt="Filter Soon" width="240"> |

| Add: validation errors | Barcode found | Barcode not found |
|---|---|---|
| <img src="docs/screenshots/form_errors.png" alt="Form errors" width="240"> | <img src="docs/screenshots/lookup_found.png" alt="Lookup found" width="240"> | <img src="docs/screenshots/lookup_not_found.png" alt="Lookup not found" width="240"> |

| Date picker (no past days) | Detail | Edit |
|---|---|---|
| <img src="docs/screenshots/date_picker.png" alt="Date picker" width="240"> | <img src="docs/screenshots/detail.png" alt="Detail" width="240"> | <img src="docs/screenshots/edit.png" alt="Edit" width="240"> |

| Delete dialog | My rules |
|---|---|
| <img src="docs/screenshots/delete_dialog.png" alt="Delete dialog" width="240"> | <img src="docs/screenshots/rules.png" alt="My rules" width="240"> |

## One thing I would improve

Scan the barcode with the camera instead of typing it (for example with `mobile_scanner`), and send a notification on the day an item becomes *Soon*. I left the camera out for now because the scanner plugin does not support Windows, and the app had to run on my teammate's Windows PC.
