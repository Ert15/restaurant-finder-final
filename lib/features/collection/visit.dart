import 'package:flutter/foundation.dart';
import 'package:restaurant_finder/core/json_fields.dart';

/// One visit to a restaurant that the user saves. Replaces the old `like`
/// flag: now it is real data on the server (R9, R13). 8 fields, immutable.
@immutable
class Visit {
  const Visit({
    this.id, // null until the server creates it
    required this.restaurantId,
    required this.restaurantName,
    required this.address,
    required this.visitDate,
    required this.amount,
    required this.rating,
    required this.notes,
  });

  final String? id;
  final String restaurantId; // id from the catalogue
  final String restaurantName;
  final String address;
  final DateTime visitDate;
  final double amount; // how much was spent
  final int rating; // 1..5
  final String notes;

  /// Derived value lives HERE, never in build() (R16).
  bool get isGreat => rating >= 4;

  factory Visit.fromJson(Map<String, dynamic> json) => Visit(
    id: json['id']?.toString(),
    restaurantId: optionalField<String>(json, 'restaurantId') ?? '',
    restaurantName: requiredField<String>(json, 'restaurantName'),
    address: optionalField<String>(json, 'address') ?? '',
    visitDate: dateField(json, 'visitDate'),
    amount: requiredField<num>(json, 'amount').toDouble(),
    rating: requiredField<num>(json, 'rating').toInt(),
    notes: optionalField<String>(json, 'notes') ?? '',
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'restaurantId': restaurantId,
    'restaurantName': restaurantName,
    'address': address,
    'visitDate': visitDate.toIso8601String(),
    'amount': amount,
    'rating': rating,
    'notes': notes,
  };

  Visit copyWith({
    String? id,
    String? restaurantId,
    String? restaurantName,
    String? address,
    DateTime? visitDate,
    double? amount,
    int? rating,
    String? notes,
  }) => Visit(
    id: id ?? this.id,
    restaurantId: restaurantId ?? this.restaurantId,
    restaurantName: restaurantName ?? this.restaurantName,
    address: address ?? this.address,
    visitDate: visitDate ?? this.visitDate,
    amount: amount ?? this.amount,
    rating: rating ?? this.rating,
    notes: notes ?? this.notes,
  );
}
