import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class Task {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final bool isImportant;
  final bool isPinned;
  final int colorValue;
  final DateTime createdAt;

  Task({
    String? id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    this.isImportant = false,
    this.isPinned = false,
    this.colorValue = 0xFFFFFFFF, // Default white
    DateTime? createdAt,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now();

  Task copyWith({
    String? title,
    String? description,
    bool? isCompleted,
    bool? isImportant,
    bool? isPinned,
    int? colorValue,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      isImportant: isImportant ?? this.isImportant,
      isPinned: isPinned ?? this.isPinned,
      colorValue: colorValue ?? this.colorValue,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'isImportant': isImportant,
      'isPinned': isPinned,
      'colorValue': colorValue,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      isCompleted: (json['isCompleted'] as bool?) ?? false,
      isImportant: (json['isImportant'] as bool?) ?? false,
      isPinned: (json['isPinned'] as bool?) ?? false,
      colorValue: (json['colorValue'] as int?) ?? 0xFFFFFFFF,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  factory Task.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Task(
      id: data['id'],
      title: data['title'],
      description: data['description'] ?? '',
      isCompleted: (data['isCompleted'] as bool?) ?? false,
      isImportant: (data['isImportant'] as bool?) ?? false,
      isPinned: (data['isPinned'] as bool?) ?? false,
      colorValue: (data['colorValue'] as int?) ?? 0xFFFFFFFF,
      createdAt: DateTime.parse(data['createdAt']),
    );
  }
}
