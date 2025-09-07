import 'dart:math';

class IdentifierGenerator {
  static const String _chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  static final Random _random = Random();

  /// Genera un identificador único para categorías basado en el nombre
  /// Formato: [PREFIJO][NÚMERO] (ej: MAR001, TOR002, DES003)
  static Future<String> generateCategoryIdentifier({
    required String categoryName,
    required List<String> existingPrefixes,
  }) async {
    // Generar prefijo basado en el nombre
    String prefix = _generatePrefixFromName(categoryName);
    
    // Si el prefijo ya existe, agregar un sufijo numérico
    String basePrefix = prefix;
    int counter = 1;
    
    while (existingPrefixes.contains(prefix)) {
      prefix = '${basePrefix}${counter.toString().padLeft(2, '0')}';
      counter++;
    }
    
    return prefix;
  }

  /// Genera un identificador único para herramientas
  /// Formato: [PREFIJO_CATEGORIA][NÚMERO] (ej: MAR001, MAR002, TOR001)
  static Future<String> generateToolIdentifier({
    required String categoryPrefix,
    required List<String> existingIdentifiers,
  }) async {
    int counter = 1;
    String identifier;
    
    do {
      identifier = '${categoryPrefix}${counter.toString().padLeft(3, '0')}';
      counter++;
    } while (existingIdentifiers.contains(identifier));
    
    return identifier;
  }

  /// Genera un prefijo a partir del nombre de la categoría
  /// Toma las primeras letras de cada palabra (máximo 3 palabras)
  static String _generatePrefixFromName(String name) {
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
    
    return prefix;
  }

  /// Genera un identificador aleatorio como fallback
  static String generateRandomIdentifier({int length = 6}) {
    return String.fromCharCodes(
      Iterable.generate(length, (_) => _chars.codeUnitAt(_random.nextInt(_chars.length)))
    );
  }

  /// Valida si un identificador es único en una lista
  static bool isUnique(String identifier, List<String> existingIdentifiers) {
    return !existingIdentifiers.contains(identifier);
  }

  /// Genera un identificador único con formato específico
  /// Útil para casos especiales donde se necesita un formato particular
  static Future<String> generateCustomIdentifier({
    required String prefix,
    required List<String> existingIdentifiers,
    int paddingLength = 3,
    String separator = '',
  }) async {
    int counter = 1;
    String identifier;
    
    do {
      String paddedNumber = counter.toString().padLeft(paddingLength, '0');
      identifier = separator.isEmpty 
          ? '$prefix$paddedNumber'
          : '$prefix$separator$paddedNumber';
      counter++;
    } while (existingIdentifiers.contains(identifier));
    
    return identifier;
  }
}
