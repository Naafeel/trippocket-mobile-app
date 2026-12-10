import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a travel expense stored with integer minor units (1 LKR = 100).
class TravelExpense {
  const TravelExpense({
    required this.id,
    required this.title,
    required this.amountMinor,
    required this.category,
    required this.expenseDate,
    required this.paymentMethod,
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
    this.hasPendingWrites = false,
  });

  final String id;
  final String title;
  final int amountMinor;
  final String category;
  final DateTime expenseDate;
  final String paymentMethod;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool hasPendingWrites;

  static const int maxAmountMinor = 1000000000; // LKR 10,000,000.00

  static const List<String> categories = [
    'Accommodation',
    'Transport',
    'Food and Dining',
    'Activities',
    'Shopping',
    'Other',
  ];

  static const List<String> paymentMethods = [
    'Cash',
    'Card',
    'Bank Transfer',
    'Other',
  ];

  /// Formats integer minor units as `LKR X.XX`.
  static String formatLkr(int amountMinor) {
    final isNegative = amountMinor < 0;
    final absMinor = amountMinor.abs();
    final major = absMinor ~/ 100;
    final minor = (absMinor % 100).toString().padLeft(2, '0');
    return '${isNegative ? '-' : ''}LKR $major.$minor';
  }

  /// Parses a decimal LKR string into integer minor units, or returns null.
  static int? parseLkrToMinor(String input) {
    final trimmed = input.trim();
    final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(trimmed);
    if (match == null) return null;

    final major = int.tryParse(match.group(1)!);
    if (major == null) return null;

    final minorPart = match.group(2) ?? '';
    final minor = int.parse(minorPart.padRight(2, '0'));
    return major * 100 + minor;
  }

  factory TravelExpense.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return TravelExpense(
      id: doc.id,
      title: (data['title'] as String?) ?? '',
      amountMinor: (data['amountMinor'] as num?)?.toInt() ?? 0,
      category: (data['category'] as String?) ?? 'Other',
      expenseDate: _parseTimestamp(data['expenseDate']),
      paymentMethod: (data['paymentMethod'] as String?) ?? 'Other',
      notes: (data['notes'] as String?) ?? '',
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
      hasPendingWrites: doc.metadata.hasPendingWrites,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title.trim(),
      'amountMinor': amountMinor,
      'category': category,
      'expenseDate': Timestamp.fromDate(expenseDate),
      'paymentMethod': paymentMethod,
      'notes': notes.trim(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  TravelExpense copyWith({
    String? id,
    String? title,
    int? amountMinor,
    String? category,
    DateTime? expenseDate,
    String? paymentMethod,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? hasPendingWrites,
  }) {
    return TravelExpense(
      id: id ?? this.id,
      title: title ?? this.title,
      amountMinor: amountMinor ?? this.amountMinor,
      category: category ?? this.category,
      expenseDate: expenseDate ?? this.expenseDate,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      notes: notes ?? this.notes,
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
