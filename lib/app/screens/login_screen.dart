import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../providers/lang_provider.dart';
import '../services/auth_service.dart';
import '../utils/server_text.dart';
import '../widgets/lang_switch.dart';
import 'qr_scan_screen.dart';

/// Tenant login: scan the QR on the login card, then type the phone number saved by the owner
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _link = TextEditingController();
  String? _code;
  String? _error;
  bool _showLink = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // The server ended the old login (new card, moved out...)
    if (ref.read(authProvider.notifier).sessionEnded) {
      WidgetsBinding.instance.addPostFrameCallback((_) => setState(() => _error = ref.read(trProvider)('app.sessionEnded')));
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    final t = ref.read(trProvider);
    final value = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const QrScanScreen()));
    if (!mounted || value == null) return;
    final code = AuthService.cardCode(value);
    setState(() {
      _code = code;
      _error = code == null ? t('login.badQr') : null;
    });
  }

  Future<void> _signIn() async {
    final t = ref.read(trProvider);
    if (_saving) return;
    final code = _code ?? (_link.text.isEmpty ? null : AuthService.cardCode(_link.text));
    if (code == null) {
      setState(() => _error = _link.text.isEmpty ? t('login.needCard') : t('login.badQr'));
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).loginWithCard(code, _phone.text.trim());
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = serverText(t, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(trProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: scheme.surfaceContainer,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(children: [
                const Align(alignment: Alignment.centerRight, child: LangSwitch()),
                const SizedBox(height: 12),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(children: [
                    Container(height: 4, color: scheme.primary),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      child: Text.rich(
                        TextSpan(children: [
                          TextSpan(text: 'RTR ', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                          TextSpan(text: 'Room', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w300)),
                        ]),
                      ),
                    ),
                    // Demo build: say clearly that nothing here is real
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      child: Chip(
                        avatar: Icon(Icons.science_outlined, size: 18, color: scheme.onTertiaryContainer),
                        label: Text(t('login.demo'), textAlign: TextAlign.center),
                        labelStyle: TextStyle(color: scheme.onTertiaryContainer),
                        backgroundColor: scheme.tertiaryContainer,
                        side: BorderSide.none,
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          Text(t('login.subtitle'), textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          _code == null
                              ? OutlinedButton.icon(
                                  onPressed: _saving ? null : _scan,
                                  icon: const Icon(Icons.qr_code_scanner),
                                  label: Text(t('login.scan')),
                                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                                )
                              : ListTile(
                                  tileColor: scheme.secondaryContainer,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  leading: Icon(Icons.check_circle, color: scheme.primary),
                                  title: Text(t('login.scanned')),
                                  trailing: TextButton(onPressed: _saving ? null : _scan, child: Text(t('login.rescan'))),
                                ),
                          if (_code == null) ...[
                            TextButton(
                              onPressed: () => setState(() => _showLink = !_showLink),
                              child: Text(t('login.pasteLink')),
                            ),
                            if (_showLink)
                              TextField(
                                controller: _link,
                                decoration: InputDecoration(labelText: t('login.link'), suffixIcon: const Icon(Icons.link)),
                              ),
                          ],
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _phone,
                            keyboardType: TextInputType.phone,
                            autofillHints: const [AutofillHints.telephoneNumber],
                            decoration: InputDecoration(labelText: t('login.phone'), suffixIcon: const Icon(Icons.phone_iphone)),
                            validator: (v) => (v == null || v.trim().length < 8) ? t('app.required') : null,
                            onFieldSubmitted: (_) => _signIn(),
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Text(_error!, style: TextStyle(color: scheme.error)),
                          ],
                          const SizedBox(height: 16),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton(
                              onPressed: _saving ? null : _signIn,
                              style: FilledButton.styleFrom(minimumSize: const Size(120, 44)),
                              child: _saving
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                                  : Text(t('login.signIn')),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(t('login.lostCard'), textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
                        ]),
                      ),
                    ),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
