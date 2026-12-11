import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../models/repair_model.dart';
import '../providers/lang_provider.dart';
import '../providers/portal_providers.dart';
import '../services/portal_service.dart';
import '../utils/base_url.dart';
import '../utils/format.dart';
import '../utils/message.dart';
import '../utils/server_text.dart';
import '../widgets/async_page.dart';
import '../widgets/image_field.dart';
import '../widgets/my_loading.dart';
import '../widgets/section_card.dart';
import '../widgets/status_chip.dart';

class RepairsScreen extends ConsumerStatefulWidget {
  const RepairsScreen({super.key});

  @override
  ConsumerState<RepairsScreen> createState() => _RepairsScreenState();
}

class _RepairsScreenState extends ConsumerState<RepairsScreen> {
  bool _busy = false;

  /// Send, approve, decline or cancel: one at a time, then reload the list
  Future<void> _run(Future<String?> Function() action) async {
    final t = ref.read(trProvider);
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final message = await action();
      ref.invalidate(repairsProvider);
      ref.invalidate(invoicesProvider);
      if (!mounted) return;
      if (message != null) showSnackBar(context, serverText(t, message));
    } catch (e) {
      if (!mounted) return;
      showSnackBar(context, serverText(t, e), error: true);
      rethrow;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(trProvider);
    return Stack(
      children: [
        AsyncPage<List<RepairModel>>(
          provider: repairsProvider,
          onRefresh: () => ref.refresh(repairsProvider.future),
          builder: (repairs) => [
            _RequestForm(onSend: _run, busy: _busy),
            if (repairs.isEmpty)
              EmptyNote(t('portal.noRepairs'), icon: Icons.build_outlined),
            for (final r in repairs)
              _RepairCard(repair: r, onRun: _run, busy: _busy),
          ],
        ),
        if (_busy) const MyLoadingCover(),
      ],
    );
  }
}

class _RequestForm extends ConsumerStatefulWidget {
  final Future<void> Function(Future<String?> Function()) onSend;
  final bool busy;
  const _RequestForm({required this.onSend, required this.busy});

  @override
  ConsumerState<_RequestForm> createState() => _RequestFormState();
}

class _RequestFormState extends ConsumerState<_RequestForm> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _details = TextEditingController();
  bool _urgent = false;
  XFile? _photo;

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (widget.busy || !_formKey.currentState!.validate()) return;
    try {
      await widget.onSend(
        () => PortalService.sendRepair(
          title: _title.text.trim(),
          description: _details.text.trim(),
          urgent: _urgent,
          photo: _photo,
        ),
      );
      if (!mounted) return;
      _title.clear();
      _details.clear();
      setState(() {
        _urgent = false;
        _photo = null;
      });
    } catch (_) {
      // The message is already shown; keep what the tenant typed
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(trProvider);
    final scheme = Theme.of(context).colorScheme;
    return SectionCard(
      icon: Icons.build,
      title: t('portal.askRepair'),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _title,
              maxLength: 150,
              decoration: InputDecoration(
                labelText: t('portal.whatBroken'),
                hintText: t('portal.whatBrokenEg'),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? t('app.required') : null,
            ),
            TextField(
              controller: _details,
              maxLines: 3,
              maxLength: 2000,
              decoration: InputDecoration(
                labelText: t('portal.detailsOptional'),
              ),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _urgent,
              onChanged: (v) => setState(() => _urgent = v ?? false),
              title: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: t('portal.urgent'),
                      style: TextStyle(
                        color: scheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextSpan(text: ' ${t('portal.urgentEg')}'),
                  ],
                ),
              ),
            ),
            Text(t('portal.photoOptional')),
            const SizedBox(height: 6),
            ImageField(
              file: _photo,
              enabled: !widget.busy,
              onChanged: (f) => setState(() => _photo = f),
              chooseLabel: t('app.chooseImage'),
              cameraLabel: t('app.takePhoto'),
              emptyLabel: t('app.noFile'),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: widget.busy ? null : _send,
              icon: const Icon(Icons.send),
              label: Text(t('portal.sendRequest')),
            ),
          ],
        ),
      ),
    );
  }
}

class _RepairCard extends ConsumerWidget {
  final RepairModel repair;
  final Future<void> Function(Future<String?> Function()) onRun;
  final bool busy;
  const _RepairCard({
    required this.repair,
    required this.onRun,
    required this.busy,
  });

  Future<void> _safe(Future<String?> Function() action) async {
    try {
      await onRun(action);
    } catch (_) {
      // Already shown as a message
    }
  }

  Future<void> _decline(BuildContext context, Translator t) async {
    final reason = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(t('portal.disagree')),
        content: TextField(
          controller: reason,
          maxLength: 500,
          decoration: InputDecoration(labelText: t('app.reason')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(t('common.cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(t('portal.disagree')),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _safe(
        () => PortalService.declineRepair(repair.id, reason.text.trim()),
      );
    }
    reason.dispose();
  }

  void _photo(BuildContext context, String? url) {
    final link = BaseUrl.fix(url);
    if (link == null) return;
    showDialog(
      context: context,
      builder: (_) =>
          Dialog(child: InteractiveViewer(child: Image.network(link))),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(trProvider);
    final lang = t.lang;
    final theme = Theme.of(context);
    final r = repair;
    final tone = switch (r.status) {
      'done' => ChipTone.good,
      'in_progress' => ChipTone.warn,
      'cancelled' => ChipTone.quiet,
      _ => ChipTone.info,
    };

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (r.isUrgent)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: StatusChip(t('portal.urgent'), tone: ChipTone.bad),
                  ),
                Expanded(
                  child: Text(r.title, style: theme.textTheme.titleMedium),
                ),
                StatusChip(t('repair.${r.status}'), tone: tone),
              ],
            ),
            if (r.createdAt != null)
              Text(
                Fmt.date(r.createdAt, lang),
                style: theme.textTheme.bodySmall,
              ),
            if (r.description != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(r.description!),
              ),
            Wrap(
              spacing: 4,
              children: [
                if (r.photoUrl != null)
                  TextButton.icon(
                    onPressed: () => _photo(context, r.photoUrl),
                    icon: const Icon(Icons.photo_camera, size: 18),
                    label: Text(t('portal.before')),
                  ),
                if (r.afterPhotoUrl != null)
                  TextButton.icon(
                    onPressed: () => _photo(context, r.afterPhotoUrl),
                    icon: const Icon(Icons.photo_camera, size: 18),
                    label: Text(t('portal.after')),
                  ),
              ],
            ),
            if (r.staffNote != null)
              Row(
                children: [
                  const Icon(Icons.chat_bubble_outline, size: 16),
                  const SizedBox(width: 6),
                  Expanded(child: Text(r.staffNote!)),
                ],
              ),

            // The cost estimate the owner wrote
            if (r.costUsd != null && r.costUsd! > 0)
              Container(
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: r.paidBy == 'tenant'
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          InfoRow(
                            label: t('portal.materials'),
                            value: Fmt.usd(r.materialsUsd),
                          ),
                          InfoRow(
                            label: t('portal.labor'),
                            value: Fmt.usd(r.laborUsd),
                          ),
                          InfoRow(
                            label: t('portal.totalTenant'),
                            value: Fmt.usd(r.costUsd),
                            strong: true,
                          ),
                          if (r.chargeMode != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                t('charge.${r.chargeMode}'),
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          if (r.waitingForMe) ...[
                            const SizedBox(height: 6),
                            Text(
                              t('portal.pleaseApprove'),
                              style: const TextStyle(
                                color: Color(0xFFB8860B),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFF28A745),
                                    ),
                                    onPressed: busy
                                        ? null
                                        : () async {
                                            final ok = await confirmDialog(
                                              context,
                                              title: t('portal.agreePayQ', {
                                                'amount': Fmt.usd(r.costUsd),
                                              }),
                                              yes: t('portal.agree'),
                                              no: t('common.cancel'),
                                            );
                                            if (ok) {
                                              await _safe(
                                                () =>
                                                    PortalService.approveRepair(
                                                      r.id,
                                                    ),
                                              );
                                            }
                                          },
                                    icon: const Icon(Icons.check),
                                    label: Text(t('portal.agree')),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: busy
                                        ? null
                                        : () => _decline(context, t),
                                    icon: const Icon(Icons.close),
                                    label: Text(t('portal.disagree')),
                                  ),
                                ),
                              ],
                            ),
                          ] else if (r.approval == 'approved')
                            Text(
                              t('portal.agreed'),
                              style: const TextStyle(color: Color(0xFF28A745)),
                            )
                          else if (r.approval == 'declined')
                            Text(
                              '${t('portal.youDeclined')}${r.declineReason != null ? ': ${r.declineReason}' : ''} · ${t('portal.waitOwner')}',
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                        ],
                      )
                    : Row(
                        children: [
                          const Icon(Icons.home_outlined, size: 18),
                          const SizedBox(width: 6),
                          Text(t('portal.ownerPays')),
                        ],
                      ),
              ),

            if (r.canCancel)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: OutlinedButton.icon(
                    onPressed: busy
                        ? null
                        : () async {
                            final ok = await confirmDialog(
                              context,
                              title: t('portal.cancelRequestQ'),
                              yes: t('portal.yesCancel'),
                              no: t('common.close'),
                            );
                            if (ok) {
                              await _safe(
                                () => PortalService.cancelRepair(r.id),
                              );
                            }
                          },
                    icon: const Icon(Icons.close),
                    label: Text(t('portal.cancelRequest')),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
