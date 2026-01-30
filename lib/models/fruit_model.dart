import 'package:cloud_firestore/cloud_firestore.dart';

/// Fruit model for demonstration
/// Represents a fruit item with offline-first support
class FruitModel {
  final String id;
  final String name;
  final String? color;
  final double? price;
  final int stockCount;
  final DateTime modifiedAt;
  final bool isDeleted;

  FruitModel({
    required this.id,
    required this.name,
    this.color,
    this.price,
    this.stockCount = 0,
    required this.modifiedAt,
    this.isDeleted = false,
  });

  /// Create from Firestore document
  factory FruitModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FruitModel(
      id: doc.id,
      name: data['name'] ?? '',
      color: data['color'],
      price: (data['price'] as num?)?.toDouble(),
      stockCount: data['stockCount'] ?? 0,
      modifiedAt: (data['modifiedAt'] as Timestamp).toDate(),
      isDeleted: data['isDeleted'] ?? false,
    );
  }

  /// Convert to SQLite map for storage
  Map<String, dynamic> toSQLiteMap() {
    return {
      'id': id,
      'name': name,
      'color': color,
      'price': price,
      'stock_count': stockCount,
      'modified_at': modifiedAt.millisecondsSinceEpoch,
      'synced_at': DateTime.now().millisecondsSinceEpoch,
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  /// Create from SQLite map
  factory FruitModel.fromSQLiteMap(Map<String, dynamic> map) {
    return FruitModel(
      id: map['id'],
      name: map['name'],
      color: map['color'],
      price: map['price'],
      stockCount: map['stock_count'] ?? 0,
      modifiedAt: DateTime.fromMillisecondsSinceEpoch(map['modified_at']),
      isDeleted: (map['is_deleted'] ?? 0) == 1,
    );
  }

  /// Convert to Firestore map for writing
  Map<String, dynamic> toFirestoreMap() {
    return {
      'name': name,
      'color': color,
      'price': price,
      'stockCount': stockCount,
      'modifiedAt': Timestamp.fromDate(modifiedAt),
      'isDeleted': isDeleted,
    };
  }

  /// Create a copy with updated fields
  FruitModel copyWith({
    String? id,
    String? name,
    String? color,
    double? price,
    int? stockCount,
    DateTime? modifiedAt,
    bool? isDeleted,
  }) {
    return FruitModel(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      price: price ?? this.price,
      stockCount: stockCount ?? this.stockCount,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  String toString() {
    return 'FruitModel(id: $id, name: $name, color: $color, price: $price, stock: $stockCount)';
  }
}
