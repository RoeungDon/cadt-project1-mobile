import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/invoice_model.dart';
import '../providers/lang_provider.dart';
import '../providers/portal_providers.dart';
import '../utils/format.dart';
import '../widgets/async_page.dart';
import '../widgets/section_card.dart';
import '../widgets/status_chip.dart';
import 'pay_sheet.dart';

class InvoicesScreen extends ConsumerWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(trProvider);
    final proofs = ref.watch(proofsProvider).value?.$1 ?? const <ProofModel>[];

    return AsyncPage<List<InvoiceModel>>(
      provider: invoicesProvider,
      onRefresh: () {
        ref.invalidate(proofsProvider);
        return ref.refresh(invoicesProvider.future);
      },
      builder: (invoices) {
        final shown = invoices.where((i) => i.status != 'void').toList();
        if (shown.isEmpty) {
          return [
            EmptyNote(
              t('portal.noInvoices'),
              icon: Icons.receipt_long_outlined,
            ),
          ];
        }
        // The first open invoice starts opened
        final firstOpen = shown.indexWhere((i) => i.isOpen);
        return [
          for (var i = 0; i < shown.length; i++)
            _InvoiceCard(
              invoice: shown[i],
              proofs: proofs.where((p) => p.invoiceId == shown[i].id).toList(),
              startOpen: i == firstOpen,
            ),
        ];
      },
    );
  }
}

(String, ChipTone) invoiceStatus(InvoiceModel i, Translator t) {
  if (i.isOpen && i.isOverdue) return (t('portal.overdue'), ChipTone.bad);
  return switch (i.status) {
    'paid' => (t('status.paid'), ChipTone.good),
    'partial' => (t('status.partial'), ChipTone.warn),
    _ => (t('status.unpaid'), ChipTone.bad),
  };
}

class _InvoiceCard extends ConsumerStatefulWidget {
  final InvoiceModel invoice;
  final List<ProofModel> proofs;
  final bool startOpen;
  const _InvoiceCard({
    required this.invoice,
    required this.proofs,
    required this.startOpen,
  });

  @override
  ConsumerState<_InvoiceCard> createState() => _InvoiceCardState();
}

class _InvoiceCardState extends ConsumerState<_InvoiceCard> {
  late bool _open = widget.startOpen;

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(trProvider);
    final lang = t.lang;
    final i = widget.invoice;
    final theme = Theme.of(context);
    final (statusText, tone) = invoiceStatus(i, t);

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          Fmt.period(i.titlePeriod, lang),
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(i.invoiceNumber, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        Fmt.riel(i.totalRiel),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      StatusChip(statusText, tone: tone),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_open) _details(context, t, i),
        ],
      ),
    );
  }

  Widget _details(BuildContext context, Translator t, InvoiceModel i) {
    final lang = t.lang;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(height: 1),
          if (i.rentRiel > 0)
            InfoRow(
              label: '${t('portal.rent')} ${Fmt.period(i.rentPeriod, lang)}',
              sub: i.occupiedDays != null
                  ? '${i.occupiedDays}/${i.daysInMonth} ${t('portal.days')} · ${Fmt.usd(i.rentFullUsd)}'
                  : null,
              value: Fmt.riel(i.rentRiel),
            ),
          if (i.electricRoute == 'direct' && i.electric.usage > 0)
            InfoRow(
              label: '${t('portal.electricity')} ${Fmt.period(i.period, lang)}',
              sub: t('portal.paysEdc'),
              value: '-',
            )
          else if (i.electricCharged > 0)
            InfoRow(
              label: '${t('portal.electricity')} ${Fmt.period(i.period, lang)}',
              sub: '${Fmt.number(i.electric.usage)} kWh',
              value: Fmt.riel(i.electricCharged),
            ),
          if (i.water.amount > 0)
            InfoRow(
              label: '${t('portal.water')} ${Fmt.period(i.period, lang)}',
              sub: '${Fmt.number(i.water.usage)} m³',
              value: Fmt.riel(i.water.amount),
            ),
          for (final item in i.items)
            InfoRow(label: item.description, value: Fmt.riel(item.amountRiel)),
          if (i.adjustmentRiel != 0)
            InfoRow(
              label: i.adjustmentNote ?? t('portal.other'),
              value: Fmt.riel(i.adjustmentRiel),
            ),
          if (i.creditRiel > 0)
            InfoRow(
              label: t('portal.rentPrepaid'),
              value: Fmt.riel(-i.creditRiel),
            ),
          InfoRow(
            label: t('portal.total'),
            value: Fmt.riel(i.totalRiel),
            strong: true,
          ),
          InfoRow(label: t('portal.paid'), value: Fmt.riel(i.paidRiel)),
          InfoRow(
            label: t('portal.balance'),
            value: Fmt.riel(i.balanceRiel),
            strong: true,
            color: i.balanceRiel > 0 ? scheme.error : null,
          ),
          const SizedBox(height: 8),
          Text(
            t('portal.payments'),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          if (i.payments.isEmpty && widget.proofs.isEmpty)
            Text(
              t('portal.notPaidYet'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          for (final p in i.payments)
            InfoRow(
              label: '${Fmt.date(p.paidAt, lang)} · ${p.method.toUpperCase()}',
              value: Fmt.riel(p.amountRiel),
            ),
          for (final proof in widget.proofs)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.receipt, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text('${Fmt.date(proof.paidOn, lang)} · ABA'),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        proof.currency == 'USD'
                            ? Fmt.usd(proof.amount)
                            : Fmt.riel(proof.amount),
                      ),
                      StatusChip(
                        t('proof.${proof.status}'),
                        tone: switch (proof.status) {
                          'confirmed' => ChipTone.good,
                          'rejected' => ChipTone.bad,
                          _ => ChipTone.warn,
                        },
                      ),
                      if (proof.rejectReason != null)
                        Text(
                          proof.rejectReason!,
                          style: TextStyle(color: scheme.error, fontSize: 12),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          if (i.balanceRiel > 0) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                builder: (_) => PaySheet(invoice: i),
              ),
              icon: const Icon(Icons.qr_code_2),
              label: Text(t('portal.payAba')),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(46),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
