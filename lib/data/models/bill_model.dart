class BillModel {
  final String id;
  final String userId;
  final String title;
  final String category; // 'Electricity', 'Water', 'Internet', etc.
  final double amount;
  final DateTime dueDate;
  final String status; // 'pending', 'paid', 'overdue'
  final bool isRecurring;
  final String recurringInterval; // 'monthly', 'weekly', 'yearly', 'none'
  final String notes;
  final String? icon; // Added for custom category icon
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
    this.recurringInterval = 'monthly',
    this.notes = '',
    this.icon,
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
      recurringInterval: json['recurring_interval'] ?? 'monthly',
      notes: json['notes'] ?? '',
      icon: json['icon'],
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
      'recurring_interval': recurringInterval,
      'notes': notes,
      'icon': icon,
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
    String? recurringInterval,
    String? notes,
    String? icon,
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
      recurringInterval: recurringInterval ?? this.recurringInterval,
      notes: notes ?? this.notes,
      icon: icon ?? this.icon,
      createdAt: createdAt,
    );
  }
}
