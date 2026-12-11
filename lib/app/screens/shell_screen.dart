import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../providers/lang_provider.dart';
import '../providers/portal_providers.dart';
import '../utils/message.dart';
import '../widgets/lang_switch.dart';
import 'deposit_screen.dart';
import 'home_screen.dart';
import 'invoices_screen.dart';
import 'repairs_screen.dart';
import 'utilities_screen.dart';

/// Header (name, room, language, help, log out) + 5 bottom tabs
class ShellScreen extends ConsumerWidget {
  const ShellScreen({super.key});

  static const _pages = [
    HomeScreen(),
    InvoicesScreen(),
    UtilitiesScreen(),
    RepairsScreen(),
    DepositScreen(),
  ];

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final t = ref.read(trProvider);
    final ok = await confirmDialog(
      context,
      title: t('app.logoutQ'),
      yes: t('portal.logout'),
      no: t('common.cancel'),
    );
    if (ok) await ref.read(authProvider.notifier).logout();
  }

  void _help(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => const _HelpSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(trProvider);
    final user = ref.watch(authProvider).value;
    final tab = ref.watch(tabProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF343A40),
        foregroundColor: Colors.white,
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              user?.name ?? '',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            Text(
              '${t('portal.room')} ${user?.roomNumber ?? ''}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: LangSwitch(),
          ),
          IconButton(
            tooltip: t('portal.help'),
            onPressed: () => _help(context, ref),
            icon: const Icon(Icons.help_outline),
          ),
          IconButton(
            tooltip: t('portal.logout'),
            onPressed: () => _logout(context, ref),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: IndexedStack(index: tab, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => ref.read(tabProvider.notifier).go(i),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: t('portal.tab.home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: t('portal.tab.invoices'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.bolt_outlined),
            selectedIcon: const Icon(Icons.bolt),
            label: t('portal.tab.meters'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.build_outlined),
            selectedIcon: const Icon(Icons.build),
            label: t('portal.tab.repairs'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.savings_outlined),
            selectedIcon: const Icon(Icons.savings),
            label: t('portal.tab.deposit'),
          ),
        ],
      ),
    );
  }
}

class _HelpSheet extends ConsumerWidget {
  const _HelpSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(trProvider);
    final contact = ref.watch(contactProvider).value;
    final name = contact?['name'];
    final phone = contact?['phone'];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('portal.help'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(t('app.helpText')),
            const SizedBox(height: 12),
            if (name != null || phone != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_outline),
                title: Text('${t('app.owner')}: ${name ?? ''}'),
                subtitle: phone == null ? null : SelectableText('$phone'),
              ),
          ],
        ),
      ),
    );
  }
}
