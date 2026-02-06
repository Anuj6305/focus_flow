import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- Tasks ---

  Stream<List<Task>> getTasksStream(String uid) {
    return _db.collection('users').doc(uid).collection('tasks').snapshots().map(
      (snapshot) {
        return snapshot.docs.map((doc) => Task.fromFirestore(doc)).toList();
      },
    );
  }

  Future<void> addTask(String uid, Task task) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('tasks')
        .doc(task.id)
        .set(task.toJson());
  }

  Future<void> updateTask(String uid, Task task) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('tasks')
        .doc(task.id)
        .update(task.toJson());
  }

  Future<void> deleteTask(String uid, String taskId) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('tasks')
        .doc(taskId)
        .delete();
  }

  // --- User Profile ---

  Future<void> saveUserName(String uid, String name) async {
    await _db.collection('users').doc(uid).set({
      'name': name,
    }, SetOptions(merge: true));
  }

  Future<String?> loadUserName(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return doc.data()!['name'] as String?;
    }
    return null;
  }

  Future<void> saveProfileImage(String uid, String path) async {
    // Note: In a real app, you'd upload to Storage. For now, we save local path string to Firestore
    // effectively "syncing" the setting, though other devices won't see the local file.
    // Given the prompt rules "DO NOT include Firebase Storage", we store the path string.
    await _db.collection('users').doc(uid).set({
      'profileImagePath': path,
    }, SetOptions(merge: true));
  }

  Future<String?> loadProfileImage(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return doc.data()!['profileImagePath'] as String?;
    }
    return null;
  }
}
