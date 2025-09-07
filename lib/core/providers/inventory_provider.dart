import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/category.dart';
import '../models/tool.dart';

class InventoryProvider with ChangeNotifier {
  List<Category> _categories = [];
  List<Tool> _tools = [];
  bool _isLoading = false;
  
  List<Category> get categories => _categories;
  List<Tool> get tools => _tools;
  bool get isLoading => _isLoading;
  
  Future<void> loadCategories() async {
    _isLoading = true;
    // Removemos la primera llamada a notifyListeners() para evitar el error durante build
    
    try {
      final db = await DatabaseHelper.instance.database;
      final result = await db.query('categories', orderBy: 'name ASC');
      _categories = result.map((map) => Category.fromMap(map)).toList();
    } catch (e) {
      debugPrint('Error loading categories: $e');
    }
    
    _isLoading = false;
    notifyListeners();
  }
  
  Future<void> loadTools() async {
    _isLoading = true;
    // Removemos la primera llamada a notifyListeners() para evitar el error durante build
    
    try {
      final db = await DatabaseHelper.instance.database;
      final result = await db.query('tools', orderBy: 'name ASC');
      _tools = result.map((map) => Tool.fromMap(map)).toList();
    } catch (e) {
      debugPrint('Error loading tools: $e');
    }
    
    _isLoading = false;
    notifyListeners();
  }
  
  Future<bool> addCategory(Category category) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.insert('categories', category.toMap());
      await loadCategories();
      return true;
    } catch (e) {
      debugPrint('Error adding category: $e');
      return false;
    }
  }
  
  Future<bool> addTool(Tool tool) async {
    try {
      final db = await DatabaseHelper.instance.database;
      
      // Generate unique identifier
      final category = _categories.firstWhere((c) => c.id == tool.categoryId);
      final identifier = await _generateToolIdentifier(category.prefix);
      
      final toolWithId = tool.copyWith(identifier: identifier);
      await db.insert('tools', toolWithId.toMap());
      await loadTools();
      return true;
    } catch (e) {
      debugPrint('Error adding tool: $e');
      return false;
    }
  }
  
  Future<bool> updateTool(Tool tool) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.update(
        'tools',
        tool.toMap(),
        where: 'id = ?',
        whereArgs: [tool.id],
      );
      await loadTools();
      return true;
    } catch (e) {
      debugPrint('Error updating tool: $e');
      return false;
    }
  }
  
  Future<bool> deleteTool(int toolId) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.delete('tools', where: 'id = ?', whereArgs: [toolId]);
      await loadTools();
      return true;
    } catch (e) {
      debugPrint('Error deleting tool: $e');
      return false;
    }
  }
  
  Future<String> _generateToolIdentifier(String prefix) async {
    final db = await DatabaseHelper.instance.database;
    final result = await db.query(
      'tools',
      where: 'identifier LIKE ?',
      whereArgs: ['$prefix%'],
      orderBy: 'identifier DESC',
      limit: 1,
    );
    
    int nextNumber = 1;
    if (result.isNotEmpty) {
      final lastIdentifier = result.first['identifier'] as String;
      final numberPart = lastIdentifier.replaceAll(prefix, '');
      nextNumber = (int.tryParse(numberPart) ?? 0) + 1;
    }
    
    return '$prefix${nextNumber.toString().padLeft(4, '0')}';
  }
  
  List<Tool> searchTools(String query) {
    if (query.isEmpty) return _tools;
    
    return _tools.where((tool) {
      final searchLower = query.toLowerCase();
      return tool.name.toLowerCase().contains(searchLower) ||
             tool.identifier.toLowerCase().contains(searchLower) ||
             tool.variant?.toLowerCase().contains(searchLower) == true;
    }).toList();
  }
  
  List<Tool> getToolsByCategory(int categoryId) {
    return _tools.where((tool) => tool.categoryId == categoryId).toList();
  }
  
  Tool? getToolByIdentifier(String identifier) {
    try {
      return _tools.firstWhere((tool) => tool.identifier == identifier);
    } catch (e) {
      return null;
    }
  }
}
