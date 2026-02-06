import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../models/task.dart';
import '../services/firestore_service.dart';
import 'auth_controller.dart';

class TaskController extends GetxController {
  final FirestoreService _firestoreService = FirestoreService();

  var tasks = <Task>[].obs;

  @override
  void onInit() {
    super.onInit();
    // Listen to Auth changes to bind tasks stream
    ever(AuthController.instance.firebaseUser, _handleAuthChanged);
  }

  void _handleAuthChanged(User? user) {
    if (user != null) {
      tasks.bindStream(
        _firestoreService.getTasksStream(user.uid).map((list) {
          // Sort incoming stream data
          list.sort((a, b) => _compareTasks(a, b));
          return list;
        }),
      );
    } else {
      tasks.clear(); // Clear tasks on logout
    }
  }

  int get totalTasks => tasks.length;
  int get completedTasks => tasks.where((t) => t.isCompleted).length;
  int get pendingTasks => tasks.where((t) => !t.isCompleted).length;
  int get importantTasks => tasks.where((t) => t.isImportant).length;
  int get pinnedTasks => tasks.where((t) => t.isPinned).length;

  double get completionPercentage {
    if (totalTasks == 0) return 0.0;
    return completedTasks / totalTasks;
  }

  Future<void> addTask(String title, String description, int colorValue) async {
    final user = AuthController.instance.firebaseUser.value;
    if (user == null) return;

    final newTask = Task(
      title: title,
      description: description,
      colorValue: colorValue,
    );

    // Optimistic: Add locally and sort
    tasks.add(newTask);
    _sortTasks();

    await _firestoreService.addTask(user.uid, newTask);
  }

  Future<void> updateTask(
    Task task,
    String title,
    String description,
    int colorValue,
  ) async {
    final user = AuthController.instance.firebaseUser.value;
    if (user == null) return;

    final index = tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      final updatedTask = task.copyWith(
        title: title,
        description: description,
        colorValue: colorValue,
      );
      tasks[index] = updatedTask;
      _sortTasks(); // Re-sort after update
      await _firestoreService.updateTask(user.uid, updatedTask);
    }
  }

  Future<void> toggleTaskStatus(String id) async {
    final user = AuthController.instance.firebaseUser.value;
    if (user == null) return;

    final index = tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final task = tasks[index];
      final updatedTask = task.copyWith(isCompleted: !task.isCompleted);
      tasks[index] = updatedTask;
      _sortTasks(); // Re-sort after update
      await _firestoreService.updateTask(user.uid, updatedTask);
    }
  }

  Future<void> togglePinned(String id) async {
    final user = AuthController.instance.firebaseUser.value;
    if (user == null) return;

    final index = tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final task = tasks[index];

      if (!task.isPinned) {
        // Check limit
        final pinnedCount = tasks.where((t) => t.isPinned).length;
        if (pinnedCount >= 3) {
          Get.snackbar(
            'Limit Reached',
            'You can only pin up to 3 tasks.',
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 2),
          );
          return;
        }
      }

      final updatedTask = task.copyWith(isPinned: !task.isPinned);
      tasks[index] = updatedTask;
      _sortTasks(); // Re-sort after update
      await _firestoreService.updateTask(user.uid, updatedTask);
    }
  }

  Future<void> toggleImportant(String id) async {
    final user = AuthController.instance.firebaseUser.value;
    if (user == null) return;

    final index = tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final task = tasks[index];
      final updatedTask = task.copyWith(isImportant: !task.isImportant);
      tasks[index] = updatedTask;
      _sortTasks(); // Re-sort after update
      await _firestoreService.updateTask(user.uid, updatedTask);
    }
  }

  Future<void> deleteTask(String id) async {
    final user = AuthController.instance.firebaseUser.value;
    if (user == null) return;

    // Optimistic delete
    tasks.removeWhere((t) => t.id == id);
    await _firestoreService.deleteTask(user.uid, id);
  }

  void _sortTasks() {
    tasks.sort(_compareTasks);
  }

  int _compareTasks(Task a, Task b) {
    // 1. Pinned
    if (a.isPinned != b.isPinned) {
      return a.isPinned ? -1 : 1;
    }
    // 2. Important
    if (a.isImportant != b.isImportant) {
      return a.isImportant ? -1 : 1;
    }
    // 3. Normal (by Date)
    return b.createdAt.compareTo(a.createdAt);
  }
}
