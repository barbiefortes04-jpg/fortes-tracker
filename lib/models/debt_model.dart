import 'package:cloud_firestore/cloud_firestore.dart';

class Debt {
  final String id;
  final String lenderName;
  final double amount;
  final DateTime date;
  final bool isPaid;

  Debt({
    required this.id,
    required this.lenderName,
    required this.amount,
    required this.date,
    this.isPaid = false,
  });

  factory Debt.fromMap(Map<String, dynamic> data, String documentId) {
    return Debt(
      id: documentId,
      lenderName: data['lenderName'] ?? '',
      amount: (data['amount'] ?? 0.0).toDouble(),
      date: (data['date'] as Timestamp).toDate(),
      isPaid: data['isPaid'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'lenderName': lenderName,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'isPaid': isPaid,
    };
  }

  Debt copyWith({
    String? id,
    String? lenderName,
    double? amount,
    DateTime? date,
    bool? isPaid,
  }) {
    return Debt(
      id: id ?? this.id,
      lenderName: lenderName ?? this.lenderName,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      isPaid: isPaid ?? this.isPaid,
    );
  }
}
