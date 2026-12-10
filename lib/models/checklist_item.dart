import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a packing or pre-departure checklist item.
class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.title,
    required this.category,
    this.notes = '',
    this.isCompleted = false,
    required this.createdAt,
    required this.updatedAt,
    this.hasPendingWrites = false,
  });

  final String id;
  final String title;
  final String category;
  final String notes;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool hasPendingWrites;

  static const List<String> categories = [
    'Travel Documents',
    'Clothing',
    'Electronics',
    'Health and Safety',
    'Toiletries',
    'Essentials',
    'Other',
  ];

  factory ChecklistItem.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return ChecklistItem(
      id: doc.id,
      title: (data['title'] as String?) ?? '',
      category: (data['category'] as String?) ?? 'Other',
      notes: (data['notes'] as String?) ?? '',
      isCompleted: (data['isCompleted'] as bool?) ?? false,
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
      hasPendingWrites: doc.metadata.hasPendingWrites,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title.trim(),
      'category': category,
      'notes': notes.trim(),
      'isCompleted': isCompleted,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  ChecklistItem copyWith({
    String? id,
    String? title,
    String? category,
    String? notes,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? hasPendingWrites,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      hasPendingWrites: hasPendingWrites ?? this.hasPendingWrites,
    );
  }

  static DateTime _parseTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.now();
  }
}
