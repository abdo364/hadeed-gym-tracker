import 'package:flutter/services.dart';

class AppHaptics {
  AppHaptics._();

  static Future<void> tap() => HapticFeedback.lightImpact();
  static Future<void> confirmSet() => HapticFeedback.mediumImpact();
  static Future<void> prHit() async {
    await HapticFeedback.heavyImpact();
    await Future<void>.delayed(const Duration(milliseconds: 90));
    await HapticFeedback.mediumImpact();
  }
  static Future<void> timerDone() async {
    await HapticFeedback.heavyImpact();
    await Future<void>.delayed(const Duration(milliseconds: 140));
    await HapticFeedback.heavyImpact();
  }
  static Future<void> warning() => HapticFeedback.selectionClick();
}
