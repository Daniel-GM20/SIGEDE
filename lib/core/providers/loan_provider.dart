import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/loan.dart';
import '../models/tool.dart';

class LoanProvider with ChangeNotifier {
  List<Loan> _loans = [];
  List<LoanItem> _currentLoanItems = [];
  bool _isLoading = false;
  
  List<Loan> get loans => _loans;
  List<LoanItem> get currentLoanItems => _currentLoanItems;
  bool get isLoading => _isLoading;
  
  Future<void> loadLoans() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final db = await DatabaseHelper.instance.database;
      final result = await db.query('loans', orderBy: 'created_at DESC');
      _loans = result.map((map) => Loan.fromMap(map)).toList();
    } catch (e) {
      debugPrint('Error loading loans: $e');
    }
    
    _isLoading = false;
    notifyListeners();
  }
  
  Future<List<LoanItem>> getLoanItems(int loanId) async {
    try {
      final db = await DatabaseHelper.instance.database;
      final result = await db.query(
        'loan_items',
        where: 'loan_id = ?',
        whereArgs: [loanId],
        orderBy: 'date_taken DESC',
      );
      return result.map((map) => LoanItem.fromMap(map)).toList();
    } catch (e) {
      debugPrint('Error loading loan items: $e');
      return [];
    }
  }
  
  Future<bool> createLoan(String projectName, String location, String notes) async {
    if (_currentLoanItems.isEmpty) {
      throw Exception('No hay herramientas seleccionadas');
    }
    
    final now = DateTime.now();
    final loan = Loan(
      id: null,
      projectId: 1, // Default project ID, you might want to generate this properly
      projectName: projectName,
      projectLocation: location,
      startDate: now,
      endDate: null,
      status: 'active',
      notes: notes.isEmpty ? null : notes,
      createdAt: now,
      items: _currentLoanItems,
    );
    
    return await createLoanWithItems(loan, _currentLoanItems);
  }
  
  Future<bool> createLoanWithItems(Loan loan, List<LoanItem> items) async {
    try {
      final db = await DatabaseHelper.instance.database;
      
      await db.transaction((txn) async {
        // Insert loan
        final loanId = await txn.insert('loans', loan.toMap());
        
        // Insert loan items and update tool quantities
        for (var item in items) {
          final itemWithLoanId = LoanItem(
            loanId: loanId,
            toolId: item.toolId,
            toolIdentifier: item.toolIdentifier,
            toolName: item.toolName,
            quantity: item.quantity,
            dateTaken: item.dateTaken,
            status: item.status,
            notes: item.notes,
          );
          
          await txn.insert('loan_items', itemWithLoanId.toMap());
          
          // Update tool available quantity
          await txn.rawUpdate(
            'UPDATE tools SET available_quantity = available_quantity - ? WHERE id = ?',
            [item.quantity, item.toolId],
          );
        }
      });
      
      await loadLoans();
      return true;
    } catch (e) {
      debugPrint('Error creating loan: $e');
      return false;
    }
  }
  
  Future<bool> returnLoanItem(int loanItemId, int returnedQuantity, int brokenQuantity) async {
    try {
      final db = await DatabaseHelper.instance.database;
      
      await db.transaction((txn) async {
        // Get loan item
        final result = await txn.query(
          'loan_items',
          where: 'id = ?',
          whereArgs: [loanItemId],
        );
        
        if (result.isEmpty) return;
        
        final loanItem = LoanItem.fromMap(result.first);
        final totalReturned = loanItem.returnedQuantity + returnedQuantity;
        final totalBroken = loanItem.brokenQuantity + brokenQuantity;
        
        // Update loan item
        await txn.update(
          'loan_items',
          {
            'returned_quantity': totalReturned,
            'broken_quantity': totalBroken,
            'date_returned': DateTime.now().toIso8601String(),
            'status': totalReturned + totalBroken >= loanItem.quantity ? 'completed' : 'partial_return',
          },
          where: 'id = ?',
          whereArgs: [loanItemId],
        );
        
        // Update tool available quantity (only returned items, not broken)
        await txn.rawUpdate(
          'UPDATE tools SET available_quantity = available_quantity + ? WHERE id = ?',
          [returnedQuantity, loanItem.toolId],
        );
        
        // Update tool total quantity (subtract broken items)
        if (brokenQuantity > 0) {
          await txn.rawUpdate(
            'UPDATE tools SET quantity = quantity - ? WHERE id = ?',
            [brokenQuantity, loanItem.toolId],
          );
        }
      });
      
      return true;
    } catch (e) {
      debugPrint('Error returning loan item: $e');
      return false;
    }
  }
  
  Future<bool> finalizeLoan(int loanId) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.update(
        'loans',
        {
          'status': 'completed',
          'end_date': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [loanId],
      );
      
      await loadLoans();
      return true;
    } catch (e) {
      debugPrint('Error finalizing loan: $e');
      return false;
    }
  }
  
  void addToCurrentLoan(Tool tool, int quantity) {
    final existingIndex = _currentLoanItems.indexWhere(
      (item) => item.toolId == tool.id,
    );
    
    if (existingIndex >= 0) {
      _currentLoanItems[existingIndex] = LoanItem(
        loanId: 0, // Will be set when creating the loan
        toolId: tool.id!,
        toolIdentifier: tool.identifier,
        toolName: tool.name,
        quantity: _currentLoanItems[existingIndex].quantity + quantity,
        dateTaken: DateTime.now(),
        status: 'borrowed',
      );
    } else {
      _currentLoanItems.add(LoanItem(
        loanId: 0, // Will be set when creating the loan
        toolId: tool.id!,
        toolIdentifier: tool.identifier,
        toolName: tool.name,
        quantity: quantity,
        dateTaken: DateTime.now(),
        status: 'borrowed',
      ));
    }
    
    notifyListeners();
  }
  
  void removeFromCurrentLoan(int toolId) {
    _currentLoanItems.removeWhere((item) => item.toolId == toolId);
    notifyListeners();
  }
  
  void clearCurrentLoan() {
    _currentLoanItems.clear();
    notifyListeners();
  }
  
  List<Loan> getLoansHistory({DateTime? startDate, DateTime? endDate}) {
    var filteredLoans = _loans;
    
    if (startDate != null) {
      filteredLoans = filteredLoans.where((loan) => 
        loan.startDate.isAfter(startDate.subtract(const Duration(days: 1)))
      ).toList();
    }
    
    if (endDate != null) {
      filteredLoans = filteredLoans.where((loan) => 
        loan.startDate.isBefore(endDate.add(const Duration(days: 1)))
      ).toList();
    }
    
    return filteredLoans;
  }
}
