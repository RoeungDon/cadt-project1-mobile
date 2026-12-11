import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/contract_model.dart';
import '../providers/lang_provider.dart';
import '../providers/portal_providers.dart';
import '../utils/format.dart';
import '../widgets/async_page.dart';
import '../widgets/section_card.dart';

/// The rental contract as a short summary. The signed paper copy is the legal one.
class ContractScreen extends ConsumerWidget {
  const ContractScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(trProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF343A40),
        foregroundColor: Colors.white,
        title: Text(t('portal.contract')),
      ),
      body: AsyncPage<ContractModel>(
        provider: contractProvider,
        onRefresh: () => ref.refresh(contractProvider.future),
        builder: (c) => _sections(context, t, c),
      ),
    );
  }

  List<Widget> _sections(BuildContext context, Translator t, ContractModel c) {
    final lang = t.lang;
    final muted = TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    String text(String? v) => (v == null || v.trim().isEmpty) ? '-' : v;
    String days(int n) => '$n ${t('app.days')}';

    return [
      SectionCard(
        icon: Icons.description_outlined,
        title: t('contract.title'),
        child: Column(
          children: [
            InfoRow(label: t('contract.number'), value: c.number, strong: true),
            InfoRow(
              label: t('contract.from'),
              value: Fmt.date(c.startDate, lang),
            ),
            InfoRow(label: t('contract.to'), value: Fmt.date(c.endDate, lang)),
            InfoRow(
              label: t('contract.term'),
              value: t('contract.months', {'n': '${c.termMonths}'}),
              divider: c.moveOutDate != null,
            ),
            if (c.moveOutDate != null)
              InfoRow(
                label: t('contract.movedOut'),
                value: Fmt.date(c.moveOutDate, lang),
                divider: false,
              ),
          ],
        ),
      ),
      SectionCard(
        icon: Icons.people_outline,
        title: t('contract.parties'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Field(
              label: t('contract.landlord'),
              value: text(c.landlord.name),
              extra: c.landlord.phone,
            ),
            _Field(
              label: t('contract.address'),
              value: text(c.propertyAddress),
            ),
            _Field(
              label: t('contract.tenant'),
              value: text(c.tenant.name),
              extra: c.tenant.phone,
            ),
            _Field(
              label: t('contract.emergency'),
              value: text(c.emergencyName),
              extra: c.emergencyPhone,
            ),
            _Field(
              label: t('contract.occupants'),
              value: c.occupants.isEmpty
                  ? t('contract.alone')
                  : c.occupants.join(', '),
              divider: false,
            ),
          ],
        ),
      ),
      SectionCard(
        icon: Icons.meeting_room_outlined,
        title: t('contract.roomPrice'),
        child: Column(
          children: [
            InfoRow(label: t('portal.room'), value: text(c.roomNumber)),
            if (c.floor != null)
              InfoRow(
                label: t('contract.floor'),
                value: c.floor == '0' ? t('contract.groundFloor') : c.floor!,
              ),
            if (c.roomType != null)
              InfoRow(label: t('contract.type'), value: c.roomType!),
            InfoRow(
              label: t('portal.monthlyRent'),
              value: Fmt.usd(c.rentUsd),
              strong: true,
            ),
            InfoRow(
              label: t('portal.deposit'),
              value: c.depositUsd == null ? '-' : Fmt.usd(c.depositUsd),
            ),
            InfoRow(
              label: t('contract.startElectric'),
              value: '${Fmt.number(c.startElectric)} kWh',
            ),
            InfoRow(
              label: t('contract.startWater'),
              value: '${Fmt.number(c.startWater)} m³',
              divider: c.electricToEdc,
            ),
            if (c.electricToEdc)
              InfoRow(
                label: t('contract.electric'),
                value: t('contract.edc'),
                divider: false,
              ),
          ],
        ),
      ),
      SectionCard(
        icon: Icons.payments_outlined,
        title: t('contract.payment'),
        child: Column(
          children: [
            InfoRow(
              label: t('contract.dueDays'),
              value: days(c.paymentDueDays),
            ),
            if (c.paymentAccount != null)
              InfoRow(label: t('app.account'), value: c.paymentAccount!),
            InfoRow(
              label: t('contract.rate'),
              value: '\$1 = ${Fmt.riel(c.exchangeRate)}',
            ),
            InfoRow(label: t('contract.notice'), value: days(c.noticeDays)),
            InfoRow(
              label: t('contract.overstay'),
              value: days(c.maxOverstayDays),
              divider: false,
            ),
          ],
        ),
      ),
      SectionCard(
        icon: Icons.key_outlined,
        title: t('contract.handover'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (c.handoverSavedOn != null)
              Text(
                '${t('contract.savedOn')} ${Fmt.date(c.handoverSavedOn, lang)}',
                style: muted,
              ),
            if (c.keyCount != null)
              InfoRow(label: t('contract.keys'), value: '${c.keyCount}'),
            if (c.handoverItems.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(t('contract.noItems'), style: muted),
              ),
            for (final (i, item) in c.handoverItems.indexed)
              InfoRow(
                label: item.name,
                value: '× ${item.quantity}',
                sub: [
                  item.condition,
                  item.note,
                ].whereType<String>().join(' · ').ifEmptyNull,
                divider: i < c.handoverItems.length - 1,
              ),
          ],
        ),
      ),
      if (c.extraTerms.isNotEmpty)
        SectionCard(
          icon: Icons.rule,
          title: t('contract.extra'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, term) in c.extraTerms.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text('${i + 1}. $term'),
                ),
            ],
          ),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(t('contract.paperNote'), style: muted)),
          ],
        ),
      ),
    ];
  }
}

/// Label above, value under it: for names and addresses that can be long
class _Field extends StatelessWidget {
  final String label;
  final String value;
  final String? extra;
  final bool divider;
  const _Field({
    required this.label,
    required this.value,
    this.extra,
    this.divider = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: divider
            ? Border(bottom: BorderSide(color: theme.dividerColor))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: muted),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          if (extra != null) Text(extra!, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

extension on String {
  String? get ifEmptyNull => isEmpty ? null : this;
}
