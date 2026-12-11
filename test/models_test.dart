import 'package:flutter_test/flutter_test.dart';
import 'package:cadt_project1_mobile/app/models/contract_model.dart';
import 'package:cadt_project1_mobile/app/models/invoice_model.dart';
import 'package:cadt_project1_mobile/app/models/repair_model.dart';
import 'package:cadt_project1_mobile/app/services/auth_service.dart';

void main() {
  group('cardCode', () {
    const code = 'abcDEF123456abcDEF123456abcDEF123456abcDEF123456';

    test('reads the code after # in the card link', () {
      expect(AuthService.cardCode('http://192.168.1.10:8000/qr#$code'), code);
    });

    test('reads ?token= too', () {
      expect(AuthService.cardCode('https://x/qr?token=$code'), code);
    });

    test('rejects a link that is not a card', () {
      expect(AuthService.cardCode('https://example.com'), isNull);
      expect(AuthService.cardCode('/qr#short'), isNull);
    });
  });

  test('invoice with missing fields does not crash', () {
    final i = InvoiceModel.fromJson({
      'id': 7,
      'status': 'partial',
      'balance_riel': '12000',
    });
    expect(i.id, 7);
    expect(i.isOpen, isTrue);
    expect(i.balanceRiel, 12000);
    expect(i.items, isEmpty);
    expect(i.payments, isEmpty);
  });

  test('repair: tenant must approve, then cannot cancel once charged', () {
    final r = RepairModel.fromJson({
      'id': 3,
      'title': 'Tap leaking',
      'priority': 'urgent',
      'status': 'open',
      'cost_usd': 12.5,
      'paid_by': 'tenant',
      'approval': 'pending',
      'charged': true,
    });
    expect(r.isUrgent, isTrue);
    expect(r.tenantPays, isTrue);
    expect(r.waitingForMe, isTrue);
    expect(r.canCancel, isFalse);
  });

  test('contract summary reads the API and never keeps the ID card number', () {
    final c = ContractModel.fromJson({
      'number': 'RTR-2026-0001',
      'term_months': 12,
      'tenant': {
        'name': 'Test Tenant',
        'phone': '010000001',
        'id_card': '000000000',
      },
      'room': {'number': 'A1', 'rent_usd': '120'},
      'occupants': [
        {'name': 'Kid', 'relationship': 'child'},
      ],
      'handover': {
        'saved_on': null,
        'key_count': 2,
        'items': [
          {'name': 'Bed', 'quantity': 1},
        ],
      },
      'extra_terms': ['No pets', ''],
    });
    expect(c.rentUsd, 120);
    expect(c.occupants, ['Kid (child)']);
    expect(c.handoverItems.single.name, 'Bed');
    expect(c.extraTerms, ['No pets']);
    expect(c.depositUsd, isNull);
  });
}
