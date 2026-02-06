import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../screens/dashboard_screen.dart';
import '../screens/login_screen.dart';

import '../services/firestore_service.dart';

class AuthController extends GetxController {
  static AuthController get instance => Get.find();

  // Variables
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();
  late final Rx<User?> firebaseUser;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    firebaseUser = Rx<User?>(_auth.currentUser);
    firebaseUser.bindStream(_auth.userChanges());
    ever(firebaseUser, _setInitialScreen);
  }

  _setInitialScreen(User? user) {
    if (user == null) {
      Get.offAll(() => const LoginScreen());
    } else {
      Get.offAll(() => const DashboardScreen());
    }
  }

  Future<void> register(String email, String password, String name) async {
    try {
      isLoading.value = true;
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      if (userCredential.user != null) {
        await _firestoreService.saveUserName(userCredential.user!.uid, name);
      }
      // Navigation is handled by the reactive stream in _setInitialScreen
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        "Account Creation Failed",
        e.message ?? "An unknown error occurred.",
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar("Error", e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      // Navigation is handled by the reactive stream in _setInitialScreen
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        "Login Failed",
        e.message ?? "An unknown error occurred.",
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar("Error", e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
