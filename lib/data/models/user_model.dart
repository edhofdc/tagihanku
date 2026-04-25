class UserModel {
  final String userId;
  final String name;
  final String email;
  final String planType; // 'free', 'starter', 'pro', 'lifetime'
  final String subscriptionStatus; // 'active', 'inactive'
  final bool cloudEnabled;
  final DateTime createdAt;
  final int financialScore;
  final int level;
  final int xp;
  final double monthlyBudget;

  UserModel({
    required this.userId,
    required this.name,
    required this.email,
    required this.planType,
    required this.subscriptionStatus,
    required this.cloudEnabled,
    required this.createdAt,
    required this.financialScore,
    this.level = 1,
    this.xp = 0,
    this.monthlyBudget = 0.0,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['user_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      planType: json['plan_type'] ?? 'free',
      subscriptionStatus: json['subscription_status'] ?? 'active',
      cloudEnabled: json['cloud_enabled'] ?? false,
      createdAt: json['created_at'] is DateTime 
          ? json['created_at'] 
          : DateTime.parse(json['created_at'].toString()),
      financialScore: json['financial_score'] ?? 0,
      level: json['level'] ?? 1,
      xp: json['xp'] ?? 0,
      monthlyBudget: (json['monthly_budget'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'name': name,
      'email': email,
      'plan_type': planType,
      'subscription_status': subscriptionStatus,
      'cloud_enabled': cloudEnabled,
      'created_at': createdAt.toIso8601String(),
      'financial_score': financialScore,
      'level': level,
      'xp': xp,
      'monthly_budget': monthlyBudget,
    };
  }

  UserModel copyWith({
    String? name,
    String? planType,
    String? subscriptionStatus,
    bool? cloudEnabled,
    int? financialScore,
    int? level,
    int? xp,
    double? monthlyBudget,
  }) {
    return UserModel(
      userId: userId,
      name: name ?? this.name,
      email: email,
      planType: planType ?? this.planType,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      cloudEnabled: cloudEnabled ?? this.cloudEnabled,
      createdAt: createdAt,
      financialScore: financialScore ?? this.financialScore,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
    );
  }
}
