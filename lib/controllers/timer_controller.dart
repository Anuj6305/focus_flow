import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum TimerMode { focus, shortBreak }

class TimerController extends GetxController {
  // Config
  RxInt focusDuration = 25.obs; // minutes
  RxInt breakDuration = 5.obs; // minutes
  RxInt selectedThemeIndex = 0.obs;

  // State
  Rx<TimerMode> currentMode = TimerMode.focus.obs;
  RxInt timeLeft = (25 * 60).obs;
  RxBool isRunning = false.obs;
  RxDouble progress = 1.0.obs;
  RxString motivationMessage = ''.obs;

  Timer? _timer;

  final List<Map<String, Color>> themePalette = [
    {
      'light': const Color(0xFFEDE7F6),
      'dark': const Color(0xFF311B92),
    }, // Deep Purple
    {'light': const Color(0xFFE3F2FD), 'dark': const Color(0xFF0D47A1)}, // Blue
    {
      'light': const Color(0xFFE8F5E9),
      'dark': const Color(0xFF1B5E20),
    }, // Green
    {'light': const Color(0xFFE0F2F1), 'dark': const Color(0xFF004D40)}, // Teal
    {
      'light': const Color(0xFFECEFF1),
      'dark': const Color(0xFF263238),
    }, // Blue Grey
  ];

  Color get currentBackgroundColor {
    final isDark = Get.isDarkMode;
    return isDark
        ? themePalette[selectedThemeIndex.value]['dark']!
        : themePalette[selectedThemeIndex.value]['light']!;
  }

  Color get currentTextColor {
    final isDark = Get.isDarkMode;
    // On dark backgrounds, use white. on light backgrounds, use dark grey.
    return isDark ? Colors.white : Colors.blueGrey[900]!;
  }

  Color get currentAccentColor {
    // For progress bar / highlights
    final isDark = Get.isDarkMode;
    return isDark
        ? Colors.white.withValues(alpha: 0.8)
        : themePalette[selectedThemeIndex.value]['dark']!.withValues(
            alpha: 0.8,
          );
  }

  final List<String> _quotes = [
    "Focus now. Rest later.",
    "One session closer to your goal.",
    "Deep work mode on.",
    "Stay consistent, stay winning.",
    "Distraction is the enemy of progress.",
    "Keep pushing.",
  ];

  @override
  void onInit() {
    super.onInit();
    // Initialize based on defaults
    resetTimer();
  }

  void setDuration(int minutes) {
    if (currentMode.value == TimerMode.focus) {
      focusDuration.value = minutes;
    } else {
      breakDuration.value = minutes;
    }
    resetTimer();
  }

  void switchMode(TimerMode mode) {
    currentMode.value = mode;
    resetTimer();
  }

  void startTimer() {
    if (_timer != null || timeLeft.value <= 0) return;

    // Set motivation logic
    if (currentMode.value == TimerMode.focus) {
      motivationMessage.value = _quotes[Random().nextInt(_quotes.length)];
    } else {
      motivationMessage.value = "Relax and recharge.";
    }

    isRunning.value = true;
    final int initialTime = currentMode.value == TimerMode.focus
        ? focusDuration.value * 60
        : breakDuration.value * 60;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timeLeft.value > 0) {
        timeLeft.value--;
        progress.value = timeLeft.value / initialTime;
      } else {
        _stopTimer();
        isRunning.value = false;
        _showTimerCompleteNotification();
      }
    });
  }

  void pauseTimer() {
    _stopTimer();
    isRunning.value = false;
  }

  void resetTimer() {
    _stopTimer();
    final int minutes = currentMode.value == TimerMode.focus
        ? focusDuration.value
        : breakDuration.value;
    timeLeft.value = minutes * 60;
    progress.value = 1.0;
    isRunning.value = false;
    motivationMessage.value = currentMode.value == TimerMode.focus
        ? "Ready to focus?"
        : "Ready for a break?";
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _showTimerCompleteNotification() {
    Get.defaultDialog(
      title: currentMode.value == TimerMode.focus
          ? 'Focus Session Complete!'
          : 'Break Over!',
      middleText: currentMode.value == TimerMode.focus
          ? 'Great job! Take a short break.'
          : 'Ready to get back to work?',
      textConfirm: 'OK',
      confirmTextColor: Get.theme.colorScheme.onPrimary,
      onConfirm: () => Get.back(),
      barrierDismissible: false,
    );
  }

  String get timeString {
    int minutes = timeLeft.value ~/ 60;
    int seconds = timeLeft.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void onClose() {
    _stopTimer();
    super.onClose();
  }
}
