class FamilyModel {
  final String id;
  final String adminId;
  final String familyName;
  final List<String> memberIds;
  final List<String> sharedBillIds;

  FamilyModel({
    required this.id,
    required this.adminId,
    required this.familyName,
    required this.memberIds,
    required this.sharedBillIds,
  });

  factory FamilyModel.fromJson(Map<String, dynamic> json) {
    return FamilyModel(
      id: json['id'] ?? '',
      adminId: json['admin_id'] ?? '',
      familyName: json['family_name'] ?? '',
      memberIds: List<String>.from(json['member_ids'] ?? []),
      sharedBillIds: List<String>.from(json['shared_bill_ids'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'admin_id': adminId,
      'family_name': familyName,
      'member_ids': memberIds,
      'shared_bill_ids': sharedBillIds,
    };
  }
}
