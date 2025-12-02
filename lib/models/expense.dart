class Expense {
  Expense({
    required this.amount,
    required this.merchant,
    required this.currency,
    required this.createdAt,
  });

  final double amount;
  final String merchant;
  final String currency;
  final DateTime createdAt;

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      amount: (json['amount'] as num).toDouble(),
      merchant: json['merchant'] as String,
      currency: json['currency'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
