class Tool {
  final int? id;
  final String identifier;
  final String name;
  final int categoryId;
  final String? variant;
  final String? size;
  final String? material;
  final int quantity;
  final int availableQuantity;
  final String? qrCode;
  final DateTime createdAt;
  
  Tool({
    this.id,
    required this.identifier,
    required this.name,
    required this.categoryId,
    this.variant,
    this.size,
    this.material,
    required this.quantity,
    required this.availableQuantity,
    this.qrCode,
    required this.createdAt,
  });
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'identifier': identifier,
      'name': name,
      'category_id': categoryId,
      'variant': variant,
      'size': size,
      'material': material,
      'quantity': quantity,
      'available_quantity': availableQuantity,
      'qr_code': qrCode,
      'created_at': createdAt.toIso8601String(),
    };
  }
  
  factory Tool.fromMap(Map<String, dynamic> map) {
    return Tool(
      id: map['id'],
      identifier: map['identifier'],
      name: map['name'],
      categoryId: map['category_id'],
      variant: map['variant'],
      size: map['size'],
      material: map['material'],
      quantity: map['quantity'],
      availableQuantity: map['available_quantity'],
      qrCode: map['qr_code'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
  
  Tool copyWith({
    int? id,
    String? identifier,
    String? name,
    int? categoryId,
    String? variant,
    String? size,
    String? material,
    int? quantity,
    int? availableQuantity,
    String? qrCode,
    DateTime? createdAt,
  }) {
    return Tool(
      id: id ?? this.id,
      identifier: identifier ?? this.identifier,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      variant: variant ?? this.variant,
      size: size ?? this.size,
      material: material ?? this.material,
      quantity: quantity ?? this.quantity,
      availableQuantity: availableQuantity ?? this.availableQuantity,
      qrCode: qrCode ?? this.qrCode,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
