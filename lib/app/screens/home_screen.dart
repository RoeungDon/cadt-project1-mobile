import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/home_model.dart';
import '../providers/lang_provider.dart';
import '../providers/portal_providers.dart';
import '../services/portal_service.dart';
import '../utils/format.dart';
import '../utils/message.dart';
import '../utils/server_text.dart';
import '../widgets/async_page.dart';
import '../widgets/section_card.dart';
import 'contract_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(trProvider);
    final lang = t.lang;
    final scheme = Theme.of(context).colorScheme;

    return AsyncPage<HomeModel>(
      provider: homeProvider,
      onRefresh: () => ref.refresh(homeProvider.future),
      builder: (home) => [
        // Notes from the owner
        for (final a in home.announcements)
          Card(
            margin: const EdgeInsets.fromLTRB(12, 6, 12, 6),
            color: const Color(0xFF17A2B8),
            child: ListTile(
              textColor: Colors.white,
              iconColor: Colors.white,
              leading: const Icon(Icons.campaign),
              title: Text(
                a.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: a.body == null ? null : Text(a.body!),
            ),
          ),

        // What to pay now
        Card(
          margin: const EdgeInsets.fromLTRB(12, 6, 12, 6),
          color: home.balanceRiel > 0
              ? scheme.primary
              : const Color(0xFF28A745),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: DefaultTextStyle(
              style: TextStyle(color: scheme.onPrimary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    home.balanceRiel > 0
                        ? t('portal.toPay')
                        : t('portal.allPaid'),
                  ),
                  if (home.balanceRiel > 0) ...[
                    Text(
                      Fmt.riel(home.balanceRiel),
                      style: TextStyle(
                        color: scheme.onPrimary,
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '≈ ${Fmt.usd(home.balanceUsd)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 10),
                  FilledButton.tonal(
                    onPressed: () => ref.read(tabProvider.notifier).go(1),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(t('portal.seeInvoices')),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        SectionCard(
          icon: Icons.home,
          title: t('portal.myRoom'),
          child: Column(
            children: [
              InfoRow(label: t('portal.room'), value: home.roomNumber ?? '-'),
              InfoRow(
                label: t('portal.moveIn'),
                value: Fmt.date(home.moveInDate, lang),
              ),
              InfoRow(
                label: t('portal.monthlyRent'),
                value: Fmt.usd(home.rentUsd),
              ),
              InfoRow(
                label: t('portal.deposit'),
                value: Fmt.usd(home.depositUsd),
                divider: false,
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ContractScreen()),
                  ),
                  icon: const Icon(Icons.description_outlined),
                  label: Text(t('portal.contract')),
                ),
              ),
            ],
          ),
        ),

        if (home.isActive) _NoticeCard(home: home),
      ],
    );
  }
}

/// Give or cancel the move-out notice
class _NoticeCard extends ConsumerStatefulWidget {
  final HomeModel home;
  const _NoticeCard({required this.home});

  @override
  ConsumerState<_NoticeCard> createState() => _NoticeCardState();
}

class _NoticeCardState extends ConsumerState<_NoticeCard> {
  final _reason = TextEditingController();
  DateTime? _date;
  bool _saving = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: now.add(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 364)),
      initialDate: _date ?? now.add(Duration(days: widget.home.noticeDays)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _run(Future<String?> Function() action) async {
    final t = ref.read(trProvider);
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final message = await action();
      if (!mounted) return;
      showSnackBar(context, serverText(t, message ?? ''));
      _reason.clear();
      _date = null;
      ref.invalidate(homeProvider);
    } catch (e) {
      if (!mounted) return;
      showSnackBar(context, serverText(t, e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(trProvider);
    final lang = t.lang;
    final notice = widget.home.notice;
    final scheme = Theme.of(context).colorScheme;

    if (notice != null) {
      return SectionCard(
        icon: Icons.door_front_door_outlined,
        title: t('portal.notice'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${t('portal.leavingOn')} ${Fmt.date(notice.plannedMoveOutDate, lang)}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              t('portal.noticeGiven', {
                'date': Fmt.date(notice.givenOn, lang),
                'days': notice.daysOfNotice,
              }),
            ),
            if (!notice.enoughNotice)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  t('portal.shortNotice', {'days': widget.home.noticeDays}),
                  style: TextStyle(color: scheme.error),
                ),
              ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _saving
                  ? null
                  : () async {
                      final ok = await confirmDialog(
                        context,
                        title: t('portal.cancelNoticeQ'),
                        text: t('portal.cancelNoticeText'),
                        yes: t('portal.yesCancel'),
                        no: t('common.close'),
                      );
                      if (ok) await _run(PortalService.cancelNotice);
                    },
              icon: const Icon(Icons.close),
              label: Text(t('portal.cancelNotice')),
            ),
          ],
        ),
      );
    }

    return SectionCard(
      icon: Icons.door_front_door_outlined,
      title: t('portal.notice'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t('portal.noticeHelp', {'days': widget.home.noticeDays})),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _saving ? null : _pickDate,
            icon: const Icon(Icons.calendar_month),
            label: Text(
              _date == null
                  ? t('portal.moveOut')
                  : Fmt.date(Fmt.isoDate(_date!), lang),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _reason,
            maxLength: 500,
            decoration: InputDecoration(labelText: t('portal.reasonOptional')),
          ),
          FilledButton.icon(
            onPressed: (_saving || _date == null)
                ? null
                : () => _run(
                    () => PortalService.sendNotice(
                      Fmt.isoDate(_date!),
                      _reason.text.trim(),
                    ),
                  ),
            icon: const Icon(Icons.send),
            label: Text(t('portal.sendNotice')),
          ),
        ],
      ),
    );
  }
}
