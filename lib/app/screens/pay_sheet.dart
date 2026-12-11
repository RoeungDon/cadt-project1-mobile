import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../models/invoice_model.dart';
import '../providers/lang_provider.dart';
import '../providers/portal_providers.dart';
import '../services/portal_service.dart';
import '../utils/base_url.dart';
import '../utils/format.dart';
import '../utils/message.dart';
import '../utils/server_text.dart';
import '../widgets/image_field.dart';
import '../widgets/my_loading.dart';

/// Pay with ABA KHQR, then send the receipt screenshot for the owner to check
class PaySheet extends ConsumerStatefulWidget {
  final InvoiceModel invoice;
  const PaySheet({super.key, required this.invoice});

  @override
  ConsumerState<PaySheet> createState() => _PaySheetState();
}

class _PaySheetState extends ConsumerState<PaySheet> {
  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: '${widget.invoice.balanceRiel}',
  );
  final _trx = TextEditingController();
  String _currency = 'KHR';
  DateTime _paidOn = DateTime.now();
  XFile? _image;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _trx.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final t = ref.read(trProvider);
    if (_saving || !_formKey.currentState!.validate()) return;
    if (_image == null) {
      showSnackBar(context, t('app.imageRequired'), error: true);
      return;
    }
    setState(() => _saving = true);
    try {
      final message = await PortalService.sendProof(
        invoiceId: widget.invoice.id,
        image: _image!,
        currency: _currency,
        amount: _amount.text.replaceAll(',', '').trim(),
        paidOn: Fmt.isoDate(_paidOn),
        transactionRef: _trx.text.trim(),
      );
      ref.invalidate(proofsProvider);
      ref.invalidate(invoicesProvider);
      if (!mounted) return;
      Navigator.pop(context);
      showSnackBar(context, serverText(t, message ?? t('portal.receiptSent')));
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
    final payment = ref.watch(proofsProvider).value?.$2;
    final qr = BaseUrl.fix(payment?.qrUrl);
    final i = widget.invoice;
    final theme = Theme.of(context);

    return PopScope(
      canPop: !_saving,
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              0,
              20,
              MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      t('portal.payAba'),
                      style: theme.textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      '${i.invoiceNumber} · ${t('portal.balance')} ${Fmt.riel(i.balanceRiel)}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    if (qr != null)
                      Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            qr,
                            height: 240,
                            errorBuilder: (_, _, _) =>
                                const Icon(Icons.broken_image, size: 64),
                          ),
                        ),
                      )
                    else
                      Text(t('app.noQr'), textAlign: TextAlign.center),
                    if (payment?.account != null)
                      Text(
                        '${t('app.account')}: ${payment!.account}',
                        textAlign: TextAlign.center,
                      ),
                    const SizedBox(height: 8),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: '${t('portal.remarkBefore')} '),
                          TextSpan(
                            text: i.invoiceNumber,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: ' ${t('portal.remarkAfter')}'),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const Divider(height: 28),
                    Text(
                      t('portal.paidSend'),
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment(
                          value: 'KHR',
                          label: Text(t('portal.riel')),
                        ),
                        ButtonSegment(
                          value: 'USD',
                          label: Text(t('portal.dollar')),
                        ),
                      ],
                      selected: {_currency},
                      onSelectionChanged: _saving
                          ? null
                          : (s) => setState(() => _currency = s.first),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _amount,
                      enabled: !_saving,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      decoration: InputDecoration(
                        labelText: t('portal.amountPaid'),
                        prefixText: _currency == 'KHR' ? '៛ ' : '\$ ',
                      ),
                      validator: (v) =>
                          (double.tryParse((v ?? '').replaceAll(',', '')) ??
                                  0) >
                              0
                          ? null
                          : t('app.amountRequired'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _saving
                          ? null
                          : () async {
                              final now = DateTime.now();
                              final picked = await showDatePicker(
                                context: context,
                                firstDate: now.subtract(
                                  const Duration(days: 59),
                                ),
                                lastDate: now,
                                initialDate: _paidOn,
                              );
                              if (picked != null) {
                                setState(() => _paidOn = picked);
                              }
                            },
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                        '${t('portal.paidOn')}: ${Fmt.date(Fmt.isoDate(_paidOn), lang)}',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _trx,
                      enabled: !_saving,
                      maxLength: 60,
                      decoration: InputDecoration(
                        labelText: t('portal.trxOptional'),
                      ),
                    ),
                    Text(t('portal.receiptImage')),
                    const SizedBox(height: 6),
                    ImageField(
                      file: _image,
                      enabled: !_saving,
                      onChanged: (f) => setState(() => _image = f),
                      chooseLabel: t('app.chooseImage'),
                      cameraLabel: t('app.takePhoto'),
                      emptyLabel: t('app.noFile'),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _saving ? null : _send,
                      icon: const Icon(Icons.send),
                      label: Text(t('portal.sendReceipt')),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_saving) const MyLoadingCover(),
        ],
      ),
    );
  }
}
