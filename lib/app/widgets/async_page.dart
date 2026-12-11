import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../providers/lang_provider.dart';
import '../utils/server_text.dart';
import 'my_error.dart';
import 'my_loading.dart';

/// A pull-to-refresh page for one provider: loading, error + try again, or the content
class AsyncPage<T> extends ConsumerWidget {
  final ProviderListenable<AsyncValue<T>> provider;
  final Future<void> Function() onRefresh;
  final List<Widget> Function(T data) builder;

  const AsyncPage({
    super.key,
    required this.provider,
    required this.onRefresh,
    required this.builder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(trProvider);
    final async = ref.watch(provider);
    return async.when(
      data: (data) => RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(top: 6, bottom: 24),
          children: builder(data),
        ),
      ),
      error: (e, _) => MyError(
        message: serverText(t, e),
        retryLabel: t('app.retry'),
        onRetry: onRefresh,
      ),
      loading: () => const MyLoading(),
    );
  }
}

/// Empty list message inside a page
class EmptyNote extends StatelessWidget {
  final String text;
  final IconData icon;
  const EmptyNote(this.text, {super.key, this.icon = Icons.inbox_outlined});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(icon, size: 44, color: color),
          const SizedBox(height: 8),
          Text(
            text,
            style: TextStyle(color: color),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
