import 'json.dart';

class UtilityLine {
  final double? previous;
  final double? current;
  final double usage;
  final int amount;
  final String? photoUrl;

  const UtilityLine({this.previous, this.current, required this.usage, required this.amount, this.photoUrl});

  bool get hasReading => previous != null && current != null;

  factory UtilityLine.fromJson(Map<String, dynamic> j) => UtilityLine(
        previous: asDoubleOrNull(j['previous']),
        current: asDoubleOrNull(j['current']),
        usage: asDouble(j['usage']),
        amount: asInt(j['amount']),
        photoUrl: asStr(j['photo_url']),
      );
}

class InvoiceItemModel {
  final String type;
  final String description;
  final int amountRiel;
  const InvoiceItemModel({required this.type, required this.description, required this.amountRiel});

  factory InvoiceItemModel.fromJson(Map<String, dynamic> j) => InvoiceItemModel(
        type: asStr(j['type']) ?? '',
        description: asStr(j['description']) ?? '',
        amountRiel: asInt(j['amount_riel']),
      );
}

class PaymentModel {
  final String paidAt;
  final String method;
  final int amountRiel;
  const PaymentModel({required this.paidAt, required this.method, required this.amountRiel});

  factory PaymentModel.fromJson(Map<String, dynamic> j) => PaymentModel(
        paidAt: asStr(j['paid_at']) ?? '',
        method: asStr(j['method']) ?? '',
        amountRiel: asInt(j['amount_riel']),
      );
}

class InvoiceModel {
  final int id;
  final String invoiceNumber;
  final String kind;
  final String? period;
  final String? rentPeriod;
  final String? dueDate;
  final double rentFullUsd;
  final int? occupiedDays;
  final int? daysInMonth;
  final int rentRiel;
  final UtilityLine electric;
  final UtilityLine water;
  final String electricRoute;
  final int electricCharged;
  final List<InvoiceItemModel> items;
  final int creditRiel;
  final int adjustmentRiel;
  final String? adjustmentNote;
  final int totalRiel;
  final int paidRiel;
  final int balanceRiel;
  final String status;
  final bool isOverdue;
  final List<PaymentModel> payments;

  const InvoiceModel({
    required this.id,
    required this.invoiceNumber,
    required this.kind,
    this.period,
    this.rentPeriod,
    this.dueDate,
    required this.rentFullUsd,
    this.occupiedDays,
    this.daysInMonth,
    required this.rentRiel,
    required this.electric,
    required this.water,
    required this.electricRoute,
    required this.electricCharged,
    required this.items,
    required this.creditRiel,
    required this.adjustmentRiel,
    this.adjustmentNote,
    required this.totalRiel,
    required this.paidRiel,
    required this.balanceRiel,
    required this.status,
    required this.isOverdue,
    required this.payments,
  });

  bool get isOpen => status == 'unpaid' || status == 'partial';

  /// The month on the card: the rent month (paid in advance), or the utility month
  String? get titlePeriod => rentPeriod ?? period;

  factory InvoiceModel.fromJson(Map<String, dynamic> j) => InvoiceModel(
        id: asInt(j['id']),
        invoiceNumber: asStr(j['invoice_number']) ?? '',
        kind: asStr(j['kind']) ?? 'monthly',
        period: asStr(j['period']),
        rentPeriod: asStr(j['rent_period']),
        dueDate: asStr(j['due_date']),
        rentFullUsd: asDouble(j['rent_full_usd']),
        occupiedDays: j['occupied_days'] == null ? null : asInt(j['occupied_days']),
        daysInMonth: j['days_in_month'] == null ? null : asInt(j['days_in_month']),
        rentRiel: asInt(j['rent_riel']),
        electric: UtilityLine.fromJson(asMap(j['electric'])),
        water: UtilityLine.fromJson(asMap(j['water'])),
        electricRoute: asStr(j['electric_route']) ?? 'owner',
        electricCharged: asInt(j['electric_charged']),
        items: asMapList(j['items']).map(InvoiceItemModel.fromJson).toList(),
        creditRiel: asInt(j['credit_riel']),
        adjustmentRiel: asInt(j['adjustment_riel']),
        adjustmentNote: asStr(j['adjustment_note']),
        totalRiel: asInt(j['total_riel']),
        paidRiel: asInt(j['paid_riel']),
        balanceRiel: asInt(j['balance_riel']),
        status: asStr(j['status']) ?? 'unpaid',
        isOverdue: asBool(j['is_overdue']),
        payments: asMapList(j['payments']).map(PaymentModel.fromJson).toList(),
      );
}

class ProofModel {
  final int id;
  final int invoiceId;
  final String currency;
  final double amount;
  final String paidOn;
  final String status;
  final String? rejectReason;

  const ProofModel({required this.id, required this.invoiceId, required this.currency, required this.amount, required this.paidOn, required this.status, this.rejectReason});

  factory ProofModel.fromJson(Map<String, dynamic> j) => ProofModel(
        id: asInt(j['id']),
        invoiceId: asInt(j['invoice_id']),
        currency: asStr(j['currency']) ?? 'KHR',
        amount: asDouble(j['amount']),
        paidOn: asStr(j['paid_on']) ?? '',
        status: asStr(j['status']) ?? 'pending',
        rejectReason: asStr(j['reject_reason']),
      );
}

class ReadingModel {
  final String period;
  final UtilityLine electric;
  final UtilityLine water;
  const ReadingModel({required this.period, required this.electric, required this.water});

  factory ReadingModel.fromJson(Map<String, dynamic> j) => ReadingModel(
        period: asStr(j['period']) ?? '',
        electric: UtilityLine.fromJson(asMap(j['electric'])),
        water: UtilityLine.fromJson(asMap(j['water'])),
      );
}
