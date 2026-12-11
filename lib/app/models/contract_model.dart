import 'json.dart';

class ContractPerson {
  final String? name;
  final String? phone;
  const ContractPerson({this.name, this.phone});

  // The ID card number is left out on purpose: it stays on the paper contract
  factory ContractPerson.fromJson(Map<String, dynamic> j) =>
      ContractPerson(name: asStr(j['name']), phone: asStr(j['phone']));
}

class HandoverItem {
  final String name;
  final int quantity;
  final String? condition;
  final String? note;
  const HandoverItem({
    required this.name,
    required this.quantity,
    this.condition,
    this.note,
  });

  factory HandoverItem.fromJson(Map<String, dynamic> j) => HandoverItem(
    name: asStr(j['name']) ?? '',
    quantity: j['quantity'] == null ? 1 : asInt(j['quantity']),
    condition: asStr(j['condition']),
    note: asStr(j['note']),
  );
}

/// GET /api/portal/contract: the same contract the web prints, as a short summary
class ContractModel {
  final String number;
  final String? startDate;
  final String? endDate;
  final int termMonths;
  final String? moveOutDate;
  final ContractPerson landlord;
  final String? propertyAddress;
  final ContractPerson tenant;
  final String? emergencyName;
  final String? emergencyPhone;
  final List<String> occupants;
  final String? roomNumber;
  final String? floor;
  final String? roomType;
  final double rentUsd;
  final bool electricToEdc;
  final double startElectric;
  final double startWater;
  final double? depositUsd;
  final int exchangeRate;
  final String? paymentAccount;
  final int paymentDueDays;
  final int noticeDays;
  final int maxOverstayDays;
  final List<String> extraTerms;
  final String? handoverSavedOn;
  final int? keyCount;
  final List<HandoverItem> handoverItems;

  const ContractModel({
    required this.number,
    this.startDate,
    this.endDate,
    required this.termMonths,
    this.moveOutDate,
    required this.landlord,
    this.propertyAddress,
    required this.tenant,
    this.emergencyName,
    this.emergencyPhone,
    required this.occupants,
    this.roomNumber,
    this.floor,
    this.roomType,
    required this.rentUsd,
    required this.electricToEdc,
    required this.startElectric,
    required this.startWater,
    this.depositUsd,
    required this.exchangeRate,
    this.paymentAccount,
    required this.paymentDueDays,
    required this.noticeDays,
    required this.maxOverstayDays,
    required this.extraTerms,
    this.handoverSavedOn,
    this.keyCount,
    required this.handoverItems,
  });

  factory ContractModel.fromJson(Map<String, dynamic> j) {
    final tenant = asMap(j['tenant']);
    final room = asMap(j['room']);
    final meters = asMap(j['start_meters']);
    final handover = asMap(j['handover']);
    return ContractModel(
      number: asStr(j['number']) ?? '-',
      startDate: asStr(j['start_date']),
      endDate: asStr(j['end_date']),
      termMonths: asInt(j['term_months']),
      moveOutDate: asStr(j['move_out_date']),
      landlord: ContractPerson.fromJson(asMap(j['landlord'])),
      propertyAddress: asStr(j['property_address']),
      tenant: ContractPerson.fromJson(tenant),
      emergencyName: asStr(tenant['emergency_name']),
      emergencyPhone: asStr(tenant['emergency_phone']),
      occupants: asMapList(j['occupants'])
          .map(
            (p) => [
              asStr(p['name']),
              if (asStr(p['relationship']) != null)
                '(${asStr(p['relationship'])})',
            ].whereType<String>().join(' '),
          )
          .where((s) => s.isNotEmpty)
          .toList(),
      roomNumber: asStr(room['number']),
      floor: asStr(room['floor']),
      roomType: asStr(room['type']),
      rentUsd: asDouble(room['rent_usd']),
      electricToEdc: asBool(room['electric_to_edc']),
      startElectric: asDouble(meters['electric']),
      startWater: asDouble(meters['water']),
      depositUsd: asDoubleOrNull(j['deposit_usd']),
      exchangeRate: asInt(j['exchange_rate']),
      paymentAccount: asStr(j['payment_account']),
      paymentDueDays: asInt(j['payment_due_days']),
      noticeDays: asInt(j['notice_days']),
      maxOverstayDays: asInt(j['max_overstay_days']),
      extraTerms:
          (j['extra_terms'] is List ? j['extra_terms'] as List : const [])
              .map((e) => '$e')
              .where((s) => s.trim().isNotEmpty)
              .toList(),
      handoverSavedOn: asStr(handover['saved_on']),
      keyCount: handover['key_count'] == null
          ? null
          : asInt(handover['key_count']),
      handoverItems: asMapList(handover['items'])
          .map(HandoverItem.fromJson)
          .toList(),
    );
  }
}
