import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class DatabaseHelperWeb {
  static final DatabaseHelperWeb _instance = DatabaseHelperWeb._internal();
  factory DatabaseHelperWeb() => _instance;
  DatabaseHelperWeb._internal();
  
  static DatabaseHelperWeb get instance => _instance;
  
  SharedPreferences? _prefs;
  
  Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }
  
  // Simulate database operations using SharedPreferences
  Future<List<Map<String, dynamic>>> query(String table, {
    String? where,
    List<dynamic>? whereArgs,
    String? orderBy,
  }) async {
    final prefs = await this.prefs;
    final key = 'table_$table';
    final data = prefs.getString(key);
    
    if (data == null) {
      return [];
    }
    
    final List<dynamic> jsonList = jsonDecode(data);
    List<Map<String, dynamic>> results = jsonList
        .where((item) => item is Map<String, dynamic>)
        .cast<Map<String, dynamic>>()
        .toList();
    
    // Apply where clause (simplified)
    if (where != null && whereArgs != null) {
      results = results.where((row) {
        // Simple where clause implementation
        if (where.contains('username = ?') && where.contains('password = ?')) {
          return row['username'] == whereArgs[0] && row['password'] == whereArgs[1];
        }
        return true;
      }).toList();
    }
    
    // Apply orderBy (simplified)
    if (orderBy != null) {
      if (orderBy.contains('created_at DESC')) {
        results.sort((a, b) => b['created_at'].compareTo(a['created_at']));
      }
    }
    
    return results;
  }
  
  Future<int> insert(String table, Map<String, dynamic> values) async {
    final prefs = await this.prefs;
    final key = 'table_$table';
    final data = prefs.getString(key);
    
    List<Map<String, dynamic>> rows = [];
    if (data != null) {
      final List<dynamic> jsonList = jsonDecode(data);
      rows = jsonList
          .where((item) => item is Map<String, dynamic>)
          .cast<Map<String, dynamic>>()
          .toList();
    }
    
    // Generate ID
    final id = rows.isEmpty ? 1 : (rows.map((e) => e['id'] as int).reduce((a, b) => a > b ? a : b) + 1);
    values['id'] = id;
    
    rows.add(values);
    
    await prefs.setString(key, jsonEncode(rows));
    return id;
  }
  
  Future<int> update(String table, Map<String, dynamic> values, {
    String? where,
    List<dynamic>? whereArgs,
  }) async {
    final prefs = await this.prefs;
    final key = 'table_$table';
    final data = prefs.getString(key);
    
    if (data == null) return 0;
    
    final List<dynamic> jsonList = jsonDecode(data);
    List<Map<String, dynamic>> rows = jsonList
        .where((item) => item is Map<String, dynamic>)
        .cast<Map<String, dynamic>>()
        .toList();
    
    int count = 0;
    for (int i = 0; i < rows.length; i++) {
      final row = rows[i];
      bool matches = true;
      
      if (where != null && whereArgs != null) {
        if (where.contains('id = ?')) {
          matches = row['id'] == whereArgs[0];
        }
      }
      
      if (matches) {
        rows[i] = {...row, ...values};
        count++;
      }
    }
    
    await prefs.setString(key, jsonEncode(rows));
    return count;
  }
  
  Future<int> rawUpdate(String sql, List<dynamic> arguments) async {
    // Simplified implementation for raw updates
    if (sql.contains('UPDATE tools SET available_quantity')) {
      // This would need more complex implementation
      return 1;
    }
    return 1;
  }
  
  Future<void> transaction(Future<void> Function(dynamic txn) action) async {
    // For web, we'll just execute the action directly
    // In a real implementation, you might want to implement proper transaction handling
    await action(this);
  }
  
  // Initialize default data
  Future<void> initializeDefaultData() async {
    final prefs = await this.prefs;
    
    // Check if already initialized
    if (prefs.getBool('db_initialized') == true) {
      return;
    }
    
    // Insert default admin user
    await insert('users', {
      'username': 'admin',
      'password': 'admin123',
      'role': 'admin',
      'created_at': DateTime.now().toIso8601String(),
    });
    
    // Insert default categories
    final categories = [
      {'name': 'Escuadras', 'description': 'Herramientas de medición angular', 'prefix': 'ESQ'},
      {'name': 'Martillos/Mazos', 'description': 'Herramientas de percusión', 'prefix': 'MAR'},
      {'name': 'Tornillos', 'description': 'Elementos de fijación', 'prefix': 'TOR'},
      {'name': 'Destornilladores', 'description': 'Herramientas para tornillos', 'prefix': 'DES'},
      {'name': 'Llaves', 'description': 'Herramientas de ajuste', 'prefix': 'LLA'},
      {'name': 'Taladros', 'description': 'Herramientas de perforación', 'prefix': 'TAL'},
      {'name': 'Sierras', 'description': 'Herramientas de corte', 'prefix': 'SIE'},
    ];
    
    for (var category in categories) {
      await insert('categories', {
        ...category,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
    
    await prefs.setBool('db_initialized', true);
  }
}
