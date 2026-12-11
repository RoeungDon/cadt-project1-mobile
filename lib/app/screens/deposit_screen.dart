import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/deposit_model.dart';
import '../providers/lang_provider.dart';
import '../providers/portal_providers.dart';
import '../utils/format.dart';
import '../widgets/async_page.dart';
import '../widgets/section_card.dart';

class DepositScreen extends ConsumerWidget {
  const DepositScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(trProvider);
    final lang = t.lang;
    final theme = Theme.of(context);

    return AsyncPage<DepositModel>(
      provider: depositProvider,
      onRefresh: () => ref.refresh(depositProvider.future),
      builder: (d) => [
        SectionCard(
          icon: Icons.savings,
          title: t('portal.deposit'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Fmt.usd(d.balanceUsd),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (d.paidAt != null)
                Text(
                  '${t('portal.receivedOn')} ${Fmt.date(d.paidAt, lang)} · ${t('portal.deposit')} ${Fmt.usd(d.depositUsd)} · ${t('portal.rentPrepaid')} ${Fmt.usd(d.prepaidUsd)}',
                  style: theme.textTheme.bodySmall,
                )
              else
                Text(t('portal.noDeposit'), style: theme.textTheme.bodySmall),
              if (d.transactions.length > 1) ...[
                const SizedBox(height: 8),
                for (final x in d.transactions)
                  InfoRow(
                    label: x.description ?? x.type,
                    sub: Fmt.date(x.occurredOn, lang),
                    value: '${x.isIn ? '+' : '-'}${Fmt.usd(x.amountUsd.abs())}',
                  ),
              ],
            ],
          ),
        ),
        if (d.settlement != null)
          SectionCard(
            icon: Icons.fact_check_outlined,
            title: t('portal.settlement'),
            child: Column(
              children: [
                InfoRow(
                  label: t('portal.deposit'),
                  value: Fmt.usd(d.settlement!['deposit_usd'] as num?),
                ),
                InfoRow(
                  label: t('portal.unusedRent'),
                  value: Fmt.usd(d.settlement!['unused_rent_usd'] as num?),
                ),
                InfoRow(
                  label: t('portal.unpaidInvoices'),
                  value: Fmt.usd(d.settlement!['invoices_usd'] as num?),
                ),
                InfoRow(
                  label: t('portal.damage'),
                  value: Fmt.usd(d.settlement!['damage_usd'] as num?),
                ),
                InfoRow(
                  label: t('portal.refund'),
                  value: Fmt.usd(d.settlement!['refund_usd'] as num?),
                  strong: true,
                ),
                InfoRow(
                  label: t('portal.stillOwed'),
                  value: Fmt.usd(d.settlement!['owed_usd'] as num?),
                  divider: false,
                ),
              ],
            ),
          ),
        SectionCard(
          title: t('portal.terms'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var n = 1; n <= 5; n++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 22, child: Text('$n.')),
                      Expanded(child: Text(t('portal.term$n'))),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
