class BudgetModel {
  const BudgetModel({
    required this.id,
    required this.month,
    required this.categoryId,
    required this.limitAmount,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  /// YYYY-MM
  final String month;
  /// null => total monthly budget
  final String? categoryId;
  final double limitAmount;
  final DateTime createdAt;
  final DateTime updatedAt;

  BudgetModel copyWith({String? month, String? categoryId, double? limitAmount, DateTime? updatedAt}) {
    return BudgetModel(
      id: id,
      month: month ?? this.month,
      categoryId: categoryId ?? this.categoryId,
      limitAmount: limitAmount ?? this.limitAmount,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'month': month,
        'categoryId': categoryId,
        'limitAmount': limitAmount,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'updatedAt': updatedAt.toUtc().toIso8601String(),
      };

  static BudgetModel fromJson(Map<String, dynamic> json) => BudgetModel(
        id: json['id'] as String,
        month: json['month'] as String,
        categoryId: json['categoryId'] as String?,
        limitAmount: (json['limitAmount'] as num).toDouble(),
        createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
        updatedAt: DateTime.parse(json['updatedAt'] as String).toLocal(),
      );
}
