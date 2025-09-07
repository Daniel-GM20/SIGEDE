class Loan {
  final int? id;
  final int projectId;
  final String projectName;
  final String projectLocation;
  final DateTime startDate;
  final DateTime? endDate;
  final String status;
  final String? notes;
  final DateTime createdAt;
  final List<LoanItem>? items;
  
  Loan({
    this.id,
    required this.projectId,
    required this.projectName,
    required this.projectLocation,
    required this.startDate,
    this.endDate,
    required this.status,
    this.notes,
    required this.createdAt,
    this.items,
  });
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'project_id': projectId,
      'project_name': projectName,
      'project_location': projectLocation,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'status': status,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }
  
  factory Loan.fromMap(Map<String, dynamic> map) {
    return Loan(
      id: map['id'],
      projectId: map['project_id'],
      projectName: map['project_name'],
      projectLocation: map['project_location'],
      startDate: DateTime.parse(map['start_date']),
      endDate: map['end_date'] != null ? DateTime.parse(map['end_date']) : null,
      status: map['status'],
      notes: map['notes'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}

class LoanItem {
  final int? id;
  final int loanId;
  final int toolId;
  final String toolIdentifier;
  final String toolName;
  final int quantity;
  final int returnedQuantity;
  final int brokenQuantity;
  final DateTime dateTaken;
  final DateTime? dateReturned;
  final String status;
  final String? notes;
  
  LoanItem({
    this.id,
    required this.loanId,
    required this.toolId,
    required this.toolIdentifier,
    required this.toolName,
    required this.quantity,
    this.returnedQuantity = 0,
    this.brokenQuantity = 0,
    required this.dateTaken,
    this.dateReturned,
    required this.status,
    this.notes,
  });
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'loan_id': loanId,
      'tool_id': toolId,
      'tool_identifier': toolIdentifier,
      'tool_name': toolName,
      'quantity': quantity,
      'returned_quantity': returnedQuantity,
      'broken_quantity': brokenQuantity,
      'date_taken': dateTaken.toIso8601String(),
      'date_returned': dateReturned?.toIso8601String(),
      'status': status,
      'notes': notes,
    };
  }
  
  factory LoanItem.fromMap(Map<String, dynamic> map) {
    return LoanItem(
      id: map['id'],
      loanId: map['loan_id'],
      toolId: map['tool_id'],
      toolIdentifier: map['tool_identifier'],
      toolName: map['tool_name'],
      quantity: map['quantity'],
      returnedQuantity: map['returned_quantity'] ?? 0,
      brokenQuantity: map['broken_quantity'] ?? 0,
      dateTaken: DateTime.parse(map['date_taken']),
      dateReturned: map['date_returned'] != null ? DateTime.parse(map['date_returned']) : null,
      status: map['status'],
      notes: map['notes'],
    );
  }
}
