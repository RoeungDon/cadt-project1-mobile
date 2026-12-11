import 'package:image_picker/image_picker.dart';

import '../models/contract_model.dart';
import '../models/deposit_model.dart';
import '../models/home_model.dart';
import '../models/invoice_model.dart';
import '../models/json.dart';
import '../models/repair_model.dart';
import 'api.dart';

/// The tenant portal API (/api/portal/...). Every call only sees the tenant's own data.
class PortalService {
  static Map<String, dynamic> _data(dynamic body) => asMap(asMap(body)['data']);
  static List<Map<String, dynamic>> _list(dynamic body) =>
      asMapList(asMap(body)['data']);

  static Future<HomeModel> home() async =>
      HomeModel.fromJson(_data(await Api.get('portal/home')));

  static Future<List<InvoiceModel>> invoices() async =>
      _list(await Api.get('portal/invoices'))
          .map(InvoiceModel.fromJson)
          .toList();

  static Future<(List<ProofModel>, PaymentInfo)> proofs() async {
    final body = asMap(await Api.get('portal/proofs'));
    return (
      asMapList(body['data']).map(ProofModel.fromJson).toList(),
      PaymentInfo.fromJson(asMap(body['payment'])),
    );
  }

  static Future<List<ReadingModel>> readings() async =>
      _list(await Api.get('portal/meter-readings'))
          .map(ReadingModel.fromJson)
          .toList();

  static Future<DepositModel> deposit() async =>
      DepositModel.fromJson(_data(await Api.get('portal/deposit')));

  static Future<List<RepairModel>> repairs() async =>
      _list(await Api.get('portal/repairs')).map(RepairModel.fromJson).toList();

  static Future<ContractModel> contract() async =>
      ContractModel.fromJson(_data(await Api.get('portal/contract')));

  static Future<Map<String, dynamic>> contact() async =>
      _data(await Api.get('portal/contact'));

  static Future<String?> sendNotice(String date, String? reason) async => asStr(
    asMap(
      await Api.post('portal/notice', {
        'planned_move_out_date': date,
        'reason': reason,
      }),
    )['message'],
  );

  static Future<String?> cancelNotice() async =>
      asStr(asMap(await Api.delete('portal/notice'))['message']);

  static Future<String?> sendRepair({
    required String title,
    String? description,
    required bool urgent,
    XFile? photo,
  }) async {
    final body = await Api.upload(
      'portal/repairs',
      {
        'title': title,
        if (description != null && description.isNotEmpty)
          'description': description,
        'priority': urgent ? 'urgent' : 'normal',
      },
      fileField: 'photo',
      file: photo,
    );
    return asStr(asMap(body)['message']);
  }

  static Future<String?> cancelRepair(int id) async =>
      asStr(asMap(await Api.delete('portal/repairs/$id'))['message']);

  static Future<String?> approveRepair(int id) async =>
      asStr(asMap(await Api.post('portal/repairs/$id/approve'))['message']);

  static Future<String?> declineRepair(int id, String? reason) async => asStr(
    asMap(
      await Api.post('portal/repairs/$id/decline', {'reason': reason}),
    )['message'],
  );

  /// The ABA receipt for an invoice: image + amount + currency + date (+ transaction number)
  static Future<String?> sendProof({
    required int invoiceId,
    required XFile image,
    required String currency,
    required String amount,
    required String paidOn,
    String? transactionRef,
  }) async {
    final body = await Api.upload(
      'portal/invoices/$invoiceId/proofs',
      {
        'currency': currency,
        'amount': amount,
        'paid_on': paidOn,
        if (transactionRef != null && transactionRef.isNotEmpty)
          'transaction_ref': transactionRef,
      },
      fileField: 'image',
      file: image,
    );
    return asStr(asMap(body)['message']);
  }
}
