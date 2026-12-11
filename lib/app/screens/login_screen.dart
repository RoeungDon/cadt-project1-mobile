import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../providers/lang_provider.dart';
import '../services/auth_service.dart';
import '../utils/server_text.dart';
import '../widgets/lang_switch.dart';
import 'qr_scan_screen.dart';
import 'welcome_screen.dart';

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
    // The server ended the old login (new card, removed login, moved out...)
    if (ref.read(authProvider.notifier).sessionEnded) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) =>
            setState(() => _error = ref.read(trProvider)('app.sessionEnded')),
      );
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
    final value = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const QrScanScreen()),
    );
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
    final code =
        _code ?? (_link.text.isEmpty ? null : AuthService.cardCode(_link.text));
    if (code == null) {
      setState(
        () => _error = _link.text.isEmpty
            ? t('login.needCard')
            : t('login.badQr'),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(authProvider.notifier)
          .loginWithCard(code, _phone.text.trim());
      // Opened from the welcome screen: close this page, the app now shows the tenant tabs
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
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
    final text = theme.textTheme;
    final canBack = Navigator.of(context).canPop();
    final field = OutlineInputBorder(borderRadius: BorderRadius.circular(14));

    return Scaffold(
      backgroundColor: scheme.surfaceContainerLow,
      body: Stack(
        children: [
          // Blue header behind the card
          Container(
            height: 320,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [kBrandBlue, kBrandNavy],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          if (canBack)
                            IconButton(
                              onPressed: _saving
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              icon: const Icon(
                                Icons.arrow_back,
                                color: Colors.white,
                              ),
                            ),
                          const Spacer(),
                          const WhitePill(child: LangSwitch()),
                        ],
                      ),
                      const SizedBox(height: 8),
                      FadeUp(
                        child: Column(
                          children: [
                            const AppLogo(size: 76),
                            const SizedBox(height: 14),
                            Text(
                              t('login.welcome'),
                              style: text.headlineMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              t('login.subtitle'),
                              textAlign: TextAlign.center,
                              style: text.titleMedium?.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      FadeUp(
                        delay: const Duration(milliseconds: 120),
                        child: Card(
                          elevation: 6,
                          shadowColor: Colors.black26,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Demo build: say clearly that nothing here is real
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: scheme.tertiaryContainer,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.science_outlined,
                                          size: 18,
                                          color: scheme.onTertiaryContainer,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            t('login.demo'),
                                            style: text.bodyMedium?.copyWith(
                                              color: scheme.onTertiaryContainer,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  _StepLabel(
                                    number: '1',
                                    text: t('login.step1'),
                                    done: _code != null,
                                  ),
                                  const SizedBox(height: 10),
                                  _code == null
                                      ? _ScanCard(
                                          label: t('login.scanHint'),
                                          onTap: _saving ? null : _scan,
                                        )
                                      : ListTile(
                                          tileColor: scheme.secondaryContainer,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                          ),
                                          leading: Icon(
                                            Icons.check_circle,
                                            color: scheme.primary,
                                          ),
                                          title: Text(
                                            t('login.scanned'),
                                            style: text.titleMedium?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          trailing: TextButton(
                                            onPressed: _saving ? null : _scan,
                                            child: Text(t('login.rescan')),
                                          ),
                                        ),
                                  if (_code == null) ...[
                                    Align(
                                      alignment: Alignment.center,
                                      child: TextButton.icon(
                                        onPressed: () => setState(
                                          () => _showLink = !_showLink,
                                        ),
                                        icon: Icon(
                                          _showLink
                                              ? Icons.expand_less
                                              : Icons.link,
                                          size: 18,
                                        ),
                                        label: Text(
                                          t('login.pasteLink'),
                                          style: text.titleSmall,
                                        ),
                                      ),
                                    ),
                                    AnimatedSize(
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      child: _showLink
                                          ? TextField(
                                              controller: _link,
                                              decoration: InputDecoration(
                                                labelText: t('login.link'),
                                                prefixIcon: const Icon(
                                                  Icons.link,
                                                ),
                                                filled: true,
                                                border: field,
                                              ),
                                            )
                                          : const SizedBox(
                                              width: double.infinity,
                                            ),
                                    ),
                                  ],
                                  const SizedBox(height: 18),
                                  _StepLabel(
                                    number: '2',
                                    text: t('login.step2'),
                                  ),
                                  const SizedBox(height: 10),
                                  TextFormField(
                                    controller: _phone,
                                    keyboardType: TextInputType.phone,
                                    style: text.titleMedium,
                                    autofillHints: const [
                                      AutofillHints.telephoneNumber,
                                    ],
                                    decoration: InputDecoration(
                                      labelText: t('login.phone'),
                                      hintText: '012 345 678',
                                      prefixIcon: const Icon(
                                        Icons.phone_iphone,
                                      ),
                                      filled: true,
                                      border: field,
                                    ),
                                    validator: (v) =>
                                        (v == null || v.trim().length < 8)
                                        ? t('app.required')
                                        : null,
                                    onFieldSubmitted: (_) => _signIn(),
                                  ),
                                  if (_error != null) ...[
                                    const SizedBox(height: 14),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: scheme.errorContainer,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            Icons.error_outline,
                                            color: scheme.onErrorContainer,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              _error!,
                                              style: text.bodyLarge?.copyWith(
                                                color: scheme.onErrorContainer,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 20),
                                  FilledButton.icon(
                                    onPressed: _saving ? null : _signIn,
                                    icon: _saving
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(Icons.login),
                                    label: Text(t('login.signIn')),
                                    style: FilledButton.styleFrom(
                                      minimumSize: const Size.fromHeight(58),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      textStyle: text.titleLarge?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.help_outline,
                            size: 20,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              t('login.lostCard'),
                              textAlign: TextAlign.center,
                              style: text.bodyLarge?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "① Scan your login card": a numbered step, ticked when done
class _StepLabel extends StatelessWidget {
  final String number;
  final String text;
  final bool done;
  const _StepLabel({
    required this.number,
    required this.text,
    this.done = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: done ? scheme.primary : scheme.primaryContainer,
          child: done
              ? Icon(Icons.check, size: 20, color: scheme.onPrimary)
              : Text(
                  number,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

/// Simple tap area with a camera: opens the QR scanner
class _ScanCard extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const _ScanCard({required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Material(
      color: scheme.primaryContainer.withValues(alpha: 0.45),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: scheme.primary.withValues(alpha: 0.35),
          width: 1.5,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
          child: Column(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: scheme.primary,
                child: Icon(
                  Icons.photo_camera_rounded,
                  size: 32,
                  color: scheme.onPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                textAlign: TextAlign.center,
                style: text.titleMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
