import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/contract_model.dart';
import '../models/deposit_model.dart';
import '../models/home_model.dart';
import '../models/invoice_model.dart';
import '../models/repair_model.dart';
import '../services/portal_service.dart';

final homeProvider = FutureProvider.autoDispose<HomeModel>(
  (ref) => PortalService.home(),
);
final invoicesProvider = FutureProvider.autoDispose<List<InvoiceModel>>(
  (ref) => PortalService.invoices(),
);
final proofsProvider =
    FutureProvider.autoDispose<(List<ProofModel>, PaymentInfo)>(
      (ref) => PortalService.proofs(),
    );
final readingsProvider = FutureProvider.autoDispose<List<ReadingModel>>(
  (ref) => PortalService.readings(),
);
final depositProvider = FutureProvider.autoDispose<DepositModel>(
  (ref) => PortalService.deposit(),
);
final repairsProvider = FutureProvider.autoDispose<List<RepairModel>>(
  (ref) => PortalService.repairs(),
);
final contractProvider = FutureProvider.autoDispose<ContractModel>(
  (ref) => PortalService.contract(),
);
final contactProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => PortalService.contact(),
);

/// Which bottom tab is open (Home's "See invoices" button jumps to tab 1)
class TabNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void go(int index) => state = index;
}

final tabProvider = NotifierProvider<TabNotifier, int>(TabNotifier.new);
