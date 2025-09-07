import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/user.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isAuthenticated = false;
  
  User? get currentUser => _currentUser;
  bool get isAuthenticated => _isAuthenticated;
  
  Future<bool> login(String username, String password) async {
    try {
      final db = await DatabaseHelper.instance.database;
      final result = await db.query(
        'users',
        where: 'username = ? AND password = ?',
        whereArgs: [username, password],
      );
      
      if (result.isNotEmpty) {
        _currentUser = User.fromMap(result.first);
        _isAuthenticated = true;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Login error: $e');
      return false;
    }
  }
  
  Future<void> logout() async {
    _currentUser = null;
    _isAuthenticated = false;
    notifyListeners();
  }
  
  Future<bool> updatePassword(String newPassword) async {
    if (_currentUser == null) return false;
    
    try {
      final db = await DatabaseHelper.instance.database;
      await db.update(
        'users',
        {'password': newPassword},
        where: 'id = ?',
        whereArgs: [_currentUser!.id],
      );
      
      _currentUser = _currentUser!.copyWith(password: newPassword);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}

extension UserCopyWith on User {
  User copyWith({
    int? id,
    String? username,
    String? password,
    String? role,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      password: password ?? this.password,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
