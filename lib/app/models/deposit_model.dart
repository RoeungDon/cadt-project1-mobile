import 'json.dart';

class DepositTransactionModel {
  final String type;
  final double amountUsd;
  final String occurredOn;
  final String? description;
  const DepositTransactionModel({
    required this.type,
    required this.amountUsd,
    required this.occurredOn,
    this.description,
  });

  bool get isIn => type == 'received';

  factory DepositTransactionModel.fromJson(Map<String, dynamic> j) =>
      DepositTransactionModel(
        type: asStr(j['type']) ?? '',
        amountUsd: asDouble(j['amount_usd']),
        occurredOn: asStr(j['occurred_on']) ?? '',
        description: asStr(j['description']),
      );
}

class DepositModel {
  final double balanceUsd;
  final String? paidAt;
  final double depositUsd;
  final double prepaidUsd;
  final List<DepositTransactionModel> transactions;
  final Map<String, dynamic>? settlement;

  const DepositModel({
    required this.balanceUsd,
    this.paidAt,
    required this.depositUsd,
    required this.prepaidUsd,
    required this.transactions,
    this.settlement,
  });

  factory DepositModel.fromJson(Map<String, dynamic> j) {
    final moveIn = asMap(j['move_in']);
    return DepositModel(
      balanceUsd: asDouble(j['balance_usd']),
      paidAt: asStr(moveIn['paid_at']),
      depositUsd: asDouble(moveIn['deposit_usd']),
      prepaidUsd: asDouble(moveIn['prepaid_usd']),
      transactions: asMapList(j['transactions'])
          .map(DepositTransactionModel.fromJson)
          .toList(),
      settlement: j['settlement'] is Map ? asMap(j['settlement']) : null,
    );
  }
}
