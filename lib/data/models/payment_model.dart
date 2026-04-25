class PaymentModel {
  final String id;
  final String billId;
  final double paidAmount;
  final double fineAmount;
  final DateTime paymentDate;
  final String? paymentProof; // URL to Local Storage/Mock
  final String status; // 'paid'

  PaymentModel({
    required this.id,
    required this.billId,
    required this.paidAmount,
    this.fineAmount = 0,
    required this.paymentDate,
    this.paymentProof,
    this.status = 'paid',
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'] ?? '',
      billId: json['bill_id'] ?? '',
      paidAmount: (json['paid_amount'] ?? 0).toDouble(),
      fineAmount: (json['fine_amount'] ?? 0).toDouble(),
      paymentDate: json['payment_date'] is DateTime 
          ? json['payment_date'] 
          : DateTime.parse(json['payment_date'].toString()),
      paymentProof: json['payment_proof'],
      status: json['status'] ?? 'paid',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bill_id': billId,
      'paid_amount': paidAmount,
      'fine_amount': fineAmount,
      'payment_date': paymentDate.toIso8601String(),
      'payment_proof': paymentProof,
      'status': status,
    };
  }
}
