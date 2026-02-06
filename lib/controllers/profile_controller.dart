import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_controller.dart';

class ProfileController extends GetxController {
  // Observables
  var userName = 'User'.obs;
  var userEmail = ''.obs;
  var isDarkMode = false.obs;
  var greeting = ''.obs;
  var profileImagePath = ''.obs;

  // Mock Stats
  var focusStreak = 5.obs;
  var todayFocusTime = '2h 30m'.obs;

  Timer? _greetingTimer;

  static const String _keyUserName = 'user_name';
  static const String _keyProfileImage = 'profile_image_path';

  @override
  void onInit() {
    super.onInit();
    _loadLocalData();
    _updateGreeting();
    // Update greeting every minute to be accurate
    _greetingTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _updateGreeting(),
    );

    // Listen to Auth changes mainly for email display.
    // We treat profile data (name/image) as device-local,
    // so we don't clear it on logout or load from Firestore.
    ever(AuthController.instance.firebaseUser, _handleAuthChanged);
  }

  void _handleAuthChanged(User? user) {
    if (user != null) {
      userEmail.value = user.email ?? '';
    } else {
      userEmail.value = '';
      // Per requirement: "Profile should not reset on logout/login"
      // So we do NOT clear userName or profileImagePath here.
    }
  }

  @override
  void onClose() {
    _greetingTimer?.cancel();
    super.onClose();
  }

  Future<void> _loadLocalData() async {
    final prefs = await SharedPreferences.getInstance();

    final name = prefs.getString(_keyUserName);
    if (name != null && name.isNotEmpty) {
      userName.value = name;
    }

    final imagePath = prefs.getString(_keyProfileImage);
    if (imagePath != null && imagePath.isNotEmpty) {
      // Check if file still exists (optional but good)
      if (await File(imagePath).exists()) {
        profileImagePath.value = imagePath;
      }
    }
  }

  void _updateGreeting() {
    final hour = DateTime.now().hour;
    final random = Random();
    String emoji = '';

    if (hour >= 5 && hour < 12) {
      final emojis = ['🌅😺', '🌅😸', '🍳😻', '☕😽'];
      emoji = emojis[random.nextInt(emojis.length)];
      greeting.value = 'Good Morning $emoji';
    } else if (hour >= 12 && hour < 17) {
      final emojis = ['☀️😸', '☀️😻', '😎😺', '🍦😽'];
      emoji = emojis[random.nextInt(emojis.length)];
      greeting.value = 'Good Afternoon $emoji';
    } else {
      final emojis = ['🌙😻', '🌙😽', '💤😺', '🦉😸'];
      emoji = emojis[random.nextInt(emojis.length)];
      greeting.value = 'Good Evening $emoji';
    }
  }

  Future<void> updateName(String name) async {
    if (name.isNotEmpty) {
      userName.value = name;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyUserName, name);
    }
  }

  Future<void> pickProfileImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      try {
        // Save image to Application Documents Directory
        final directory = await getApplicationDocumentsDirectory();
        final String fileName =
            'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final String localPath = '${directory.path}/$fileName';

        // Copy file to permanent storage
        await File(image.path).copy(localPath);

        // Update state and persistence
        profileImagePath.value = localPath;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_keyProfileImage, localPath);
      } catch (e) {
        if (e.toString().contains('channel-error') ||
            e.toString().contains('Unable to establish connection')) {
          Get.defaultDialog(
            title: 'Restart Required',
            middleText:
                'The storage feature requires a full app restart to work correctly. Please stop and run the app again.',
            textConfirm: 'OK',
            confirmTextColor: Colors.white,
            onConfirm: () => Get.back(),
          );
        } else {
          Get.snackbar('Error', 'Failed to save image locally: $e');
        }
      }
    }
  }

  Future<void> removeProfileImage() async {
    profileImagePath.value = '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyProfileImage);
    // Optionally delete the file, but not strictly required by prompt
  }

  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
  }
}
