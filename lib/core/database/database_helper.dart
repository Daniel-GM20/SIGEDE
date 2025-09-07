import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'database_helper_web.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();
  
  static DatabaseHelper get instance => _instance;
  
  static Database? _database;
  static DatabaseHelperWeb? _webDatabase;
  
  Future<dynamic> get database async {
    if (kIsWeb) {
      _webDatabase ??= DatabaseHelperWeb.instance;
      await _webDatabase!.initializeDefaultData();
      return _webDatabase!;
    } else {
      _database ??= await _initDatabase();
      return _database!;
    }
  }
  
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'sime_inventory.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }
  
  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'admin',
        created_at TEXT NOT NULL
      )
    ''');
    
    // Categories table
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        prefix TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    
    // Tools table
    await db.execute('''
      CREATE TABLE tools (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        identifier TEXT UNIQUE NOT NULL,
        name TEXT NOT NULL,
        category_id INTEGER NOT NULL,
        variant TEXT,
        size TEXT,
        material TEXT,
        quantity INTEGER NOT NULL DEFAULT 0,
        available_quantity INTEGER NOT NULL DEFAULT 0,
        qr_code TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories (id)
      )
    ''');
    
    // Projects table
    await db.execute('''
      CREATE TABLE projects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        location TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'active',
        created_at TEXT NOT NULL
      )
    ''');
    
    // Loans table
    await db.execute('''
      CREATE TABLE loans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        project_id INTEGER NOT NULL,
        project_name TEXT NOT NULL,
        project_location TEXT NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT,
        status TEXT NOT NULL DEFAULT 'active',
        notes TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (project_id) REFERENCES projects (id)
      )
    ''');
    
    // Loan items table
    await db.execute('''
      CREATE TABLE loan_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        loan_id INTEGER NOT NULL,
        tool_id INTEGER NOT NULL,
        tool_identifier TEXT NOT NULL,
        tool_name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        returned_quantity INTEGER NOT NULL DEFAULT 0,
        broken_quantity INTEGER NOT NULL DEFAULT 0,
        date_taken TEXT NOT NULL,
        date_returned TEXT,
        status TEXT NOT NULL DEFAULT 'borrowed',
        notes TEXT,
        FOREIGN KEY (loan_id) REFERENCES loans (id),
        FOREIGN KEY (tool_id) REFERENCES tools (id)
      )
    ''');
    
    // Insert default admin user
    await db.insert('users', {
      'username': 'admin',
      'password': 'admin123',
      'role': 'admin',
      'created_at': DateTime.now().toIso8601String(),
    });
    
    // Insert default categories
    await _insertDefaultCategories(db);
  }
  
  Future<void> _insertDefaultCategories(Database db) async {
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
      await db.insert('categories', {
        ...category,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
  }
}
