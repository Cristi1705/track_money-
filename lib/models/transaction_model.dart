class TransactionModel {
  int? id;
  String title;
  double amount;
  String type; // 'income' or 'expense'
  int timestamp; // epoch milliseconds

  TransactionModel({
    this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.timestamp,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      title: map['title'],
      amount: (map['amount'] as num).toDouble(),
      type: map['type'],
      timestamp: map['timestamp'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'amount': amount,
      'type': type,
      'timestamp': timestamp,
    };
  }
}
