class Category {
  final int? id;
  final String name;
  final String? description;
  final String prefix;
  final DateTime createdAt;
  
  Category({
    this.id,
    required this.name,
    this.description,
    required this.prefix,
    required this.createdAt,
  });

  /// Constructor para crear una categoría con prefijo automático
  /// El prefijo se generará automáticamente basado en el nombre
  factory Category.withAutoPrefix({
    int? id,
    required String name,
    String? description,
    required DateTime createdAt,
  }) {
    // Generar prefijo automático basado en el nombre
    final words = name.trim().split(RegExp(r'\s+'));
    String prefix = '';
    
    for (var word in words.take(3)) {
      if (word.isNotEmpty) {
        // Limpiar caracteres especiales y tomar solo letras
        String cleanWord = word.replaceAll(RegExp(r'[^a-zA-Z]'), '');
        if (cleanWord.isNotEmpty) {
          prefix += cleanWord[0].toUpperCase();
        }
      }
    }
    
    // Si no se pudo generar prefijo, usar las primeras 3 letras del nombre
    if (prefix.isEmpty) {
      String cleanName = name.replaceAll(RegExp(r'[^a-zA-Z]'), '');
      prefix = cleanName.length >= 3 
          ? cleanName.substring(0, 3).toUpperCase()
          : cleanName.toUpperCase().padRight(3, 'X');
    }
    
    return Category(
      id: id,
      name: name,
      description: description,
      prefix: prefix,
      createdAt: createdAt,
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'prefix': prefix,
      'created_at': createdAt.toIso8601String(),
    };
  }
  
  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      prefix: map['prefix'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}
