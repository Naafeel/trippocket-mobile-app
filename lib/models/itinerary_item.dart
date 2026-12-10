import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a scheduled travel activity in the user's itinerary.
class ItineraryItem {
  const ItineraryItem({
    required this.id,
    required this.title,
    required this.location,
    required this.scheduledAt,
    required this.category,
    this.notes = '',
    this.isCompleted = false,
    required this.createdAt,
    required this.updatedAt,
    this.hasPendingWrites = false,
  });

  final String id;
  final String title;
  final String location;
  final DateTime scheduledAt;
  final String category;
  final String notes;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool hasPendingWrites;

  static const List<String> categories = [
    'Sightseeing',
    'Transport',
    'Accommodation',
    'Food and Dining',
    'Adventure',
    'Shopping',
    'Other',
  ];

  factory ItineraryItem.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return ItineraryItem(
      id: doc.id,
      title: (data['title'] as String?) ?? '',
      location: (data['location'] as String?) ?? '',
      scheduledAt: _parseTimestamp(data['scheduledAt']),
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
      'location': location.trim(),
      'scheduledAt': Timestamp.fromDate(scheduledAt),
      'category': category,
      'notes': notes.trim(),
      'isCompleted': isCompleted,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  ItineraryItem copyWith({
    String? id,
    String? title,
    String? location,
    DateTime? scheduledAt,
    String? category,
    String? notes,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? hasPendingWrites,
  }) {
    return ItineraryItem(
      id: id ?? this.id,
      title: title ?? this.title,
      location: location ?? this.location,
      scheduledAt: scheduledAt ?? this.scheduledAt,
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
