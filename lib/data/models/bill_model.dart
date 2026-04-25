class BillModel {
  final String id;
  final String userId;
  final String title;
  final String category; // 'Electricity', 'Water', 'Internet', etc.
  final double amount;
  final DateTime dueDate;
  final String status; // 'pending', 'paid', 'overdue'
  final bool isRecurring;
  final String notes;
  final DateTime createdAt;

  BillModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.category,
    required this.amount,
    required this.dueDate,
    required this.status,
    required this.isRecurring,
    this.notes = '',
    required this.createdAt,
  });

  factory BillModel.fromJson(Map<String, dynamic> json) {
    return BillModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      title: json['title'] ?? '',
      category: json['category'] ?? 'Other',
      amount: (json['amount'] ?? 0).toDouble(),
      dueDate: json['due_date'] is DateTime 
          ? json['due_date'] 
          : DateTime.parse(json['due_date'].toString()),
      status: json['status'] ?? 'pending',
      isRecurring: json['is_recurring'] ?? false,
      notes: json['notes'] ?? '',
      createdAt: json['created_at'] is DateTime 
          ? json['created_at'] 
          : DateTime.parse(json['created_at'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'category': category,
      'amount': amount,
      'due_date': dueDate.toIso8601String(),
      'status': status,
      'is_recurring': isRecurring,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  BillModel copyWith({
    String? title,
    String? category,
    double? amount,
    DateTime? dueDate,
    String? status,
    bool? isRecurring,
    String? notes,
  }) {
    return BillModel(
      id: id,
      userId: userId,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      isRecurring: isRecurring ?? this.isRecurring,
      notes: notes ?? this.notes,
      createdAt: createdAt,
    );
  }
}
