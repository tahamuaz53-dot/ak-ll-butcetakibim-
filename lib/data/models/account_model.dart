enum AccountType { cash, bank, creditCard }

class AccountModel {
  const AccountModel({
    required this.id,
    required this.name,
    required this.type,
    required this.initialBalance,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final AccountType type;
  final double initialBalance;
  final DateTime createdAt;
  final DateTime updatedAt;

  AccountModel copyWith({String? name, AccountType? type, double? initialBalance, DateTime? updatedAt}) {
    return AccountModel(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      initialBalance: initialBalance ?? this.initialBalance,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.name,
        'initialBalance': initialBalance,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'updatedAt': updatedAt.toUtc().toIso8601String(),
      };

  static AccountModel fromJson(Map<String, dynamic> json) => AccountModel(
        id: json['id'] as String,
        name: json['name'] as String,
        type: AccountType.values.byName(json['type'] as String),
        initialBalance: (json['initialBalance'] as num).toDouble(),
        createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
        updatedAt: DateTime.parse(json['updatedAt'] as String).toLocal(),
      );
}
