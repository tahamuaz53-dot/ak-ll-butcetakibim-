import 'package:akll_bte_tabikim/data/models/transaction_model.dart';

class TransactionsFilter {
  const TransactionsFilter({
    this.from,
    this.to,
    this.categoryId,
    this.accountId,
    this.type,
    this.minAmount,
    this.maxAmount,
  });

  final DateTime? from;
  final DateTime? to;
  final String? categoryId;
  final String? accountId;
  final TransactionType? type;
  final double? minAmount;
  final double? maxAmount;

  TransactionsFilter copyWith({
    DateTime? from,
    DateTime? to,
    String? categoryId,
    String? accountId,
    TransactionType? type,
    double? minAmount,
    double? maxAmount,
    bool clearCategory = false,
    bool clearAccount = false,
    bool clearType = false,
  }) {
    return TransactionsFilter(
      from: from ?? this.from,
      to: to ?? this.to,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      accountId: clearAccount ? null : (accountId ?? this.accountId),
      type: clearType ? null : (type ?? this.type),
      minAmount: minAmount ?? this.minAmount,
      maxAmount: maxAmount ?? this.maxAmount,
    );
  }

  static const empty = TransactionsFilter();
}
