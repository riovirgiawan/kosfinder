class KosModel {
  final String id;
  final String ownerId;
  final String name;
  final String? description;
  final double pricePerMonth;
  final String location;
  final String facilities;
  final DateTime createdAt;
  final DateTime updatedAt;

  const KosModel({
    required this.id,
    required this.ownerId,
    required this.name,
    this.description,
    required this.pricePerMonth,
    required this.location,
    required this.facilities,
    required this.createdAt,
    required this.updatedAt,
  });

  factory KosModel.fromMap(Map<String, dynamic> map) {
    return KosModel(
      id: map['id'] as String,
      ownerId: map['owner_id'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
      pricePerMonth: (map['price_per_month'] as num).toDouble(),
      location: map['location'] as String,
      facilities: map['facilities'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'owner_id': ownerId,
      'name': name,
      'description': description,
      'price_per_month': pricePerMonth,
      'location': location,
      'facilities': facilities,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  KosModel copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? description,
    double? pricePerMonth,
    String? location,
    String? facilities,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return KosModel(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      description: description ?? this.description,
      pricePerMonth: pricePerMonth ?? this.pricePerMonth,
      location: location ?? this.location,
      facilities: facilities ?? this.facilities,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is KosModel &&
        other.id == id &&
        other.ownerId == ownerId &&
        other.name == name &&
        other.description == description &&
        other.pricePerMonth == pricePerMonth &&
        other.location == location &&
        other.facilities == facilities &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        ownerId.hashCode ^
        name.hashCode ^
        description.hashCode ^
        pricePerMonth.hashCode ^
        location.hashCode ^
        facilities.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode;
  }
}
