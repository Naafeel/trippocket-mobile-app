import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a saved destination or point of interest.
class SavedPlace {
  const SavedPlace({
    required this.id,
    required this.name,
    required this.location,
    required this.category,
    this.notes = '',
    this.isVisited = false,
    required this.createdAt,
    required this.updatedAt,
    this.hasPendingWrites = false,
  });

  final String id;
  final String name;
  final String location;
  final String category;
  final String notes;
  final bool isVisited;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool hasPendingWrites;

  static const List<String> categories = [
    'Attraction',
    'Accommodation',
    'Food and Dining',
    'Nature',
    'Historical Site',
    'Shopping',
    'Other',
  ];

  factory SavedPlace.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return SavedPlace(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      location: (data['location'] as String?) ?? '',
      category: (data['category'] as String?) ?? 'Other',
      notes: (data['notes'] as String?) ?? '',
      isVisited: (data['isVisited'] as bool?) ?? false,
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
      hasPendingWrites: doc.metadata.hasPendingWrites,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name.trim(),
      'location': location.trim(),
      'category': category,
      'notes': notes.trim(),
      'isVisited': isVisited,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  SavedPlace copyWith({
    String? id,
    String? name,
    String? location,
    String? category,
    String? notes,
    bool? isVisited,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? hasPendingWrites,
  }) {
    return SavedPlace(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      isVisited: isVisited ?? this.isVisited,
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
