class Transaction {
  final int? id;
  final int? userId;
  final int totalAmount;
  final DateTime transactionDate;
  final String status;
  final String location;

  Transaction(
      {this.id, this.userId, required this.totalAmount, required this.transactionDate,required this.status, required this.location});

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      userId: map['userId'],
      totalAmount: map['totalAmount'],
      transactionDate: DateTime.parse(map['transactionDate']),
      status: map['status'],
      location: map['location']
    );
  }
}

class TransactionDetail {
  final String productName;
  final int quantity;
  final int priceAtTransaction;

  TransactionDetail(
      {required this.productName,
      required this.quantity,
      required this.priceAtTransaction});

  factory TransactionDetail.fromMap(Map<String, dynamic> map) {
    return TransactionDetail(
      productName: map['name'],
      quantity: map['quantity'],
      priceAtTransaction: map['priceAtTransaction'],
    );
  }
}
