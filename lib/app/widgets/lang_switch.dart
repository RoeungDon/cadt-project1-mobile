import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/lang_provider.dart';

/// ខ្មែរ | EN switch, like the web portal header
class LangSwitch extends ConsumerWidget {
  const LangSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(langProvider);
    return SegmentedButton<String>(
      showSelectedIcon: false,
      style: const ButtonStyle(
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      segments: const [
        ButtonSegment(value: 'km', label: Text('ខ្មែរ')),
        ButtonSegment(value: 'en', label: Text('EN')),
      ],
      selected: {lang},
      onSelectionChanged: (s) => ref.read(langProvider.notifier).set(s.first),
    );
  }
}
