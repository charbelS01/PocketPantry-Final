/// The three personal rules of this app, worked out from my student ID
/// 202400563.
///
/// Rule A — Soon threshold.
/// The last digit of the ID is 3 → the table says "3 or 8" → 5 days.
/// It is the constant below, used by the status rule and the tests.
///
/// Rule B — Sort order of the list.
/// The second-to-last digit is 6 → even → sort by expiry date (fewest days
/// left first, same days left in A–Z name order). See pantry_sorter.dart.
///
/// Rule C — Extra field.
/// 2+0+2+4+0+0+5+6+3 = 22, and 22 mod 3 = 1 → Storage location.
/// See storage_location.dart.
abstract final class StudentRules {
  /// Rule A: an item is Soon from 0 to this many days left (both included).
  static const int soonThresholdDays = 5;
}
