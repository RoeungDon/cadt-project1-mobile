import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/invoice_model.dart';
import '../providers/lang_provider.dart';
import '../providers/portal_providers.dart';
import '../utils/base_url.dart';
import '../utils/format.dart';
import '../widgets/async_page.dart';

/// Water and electricity, the last 12 months
class UtilitiesScreen extends ConsumerWidget {
  const UtilitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(trProvider);
    return AsyncPage<List<ReadingModel>>(
      provider: readingsProvider,
      onRefresh: () => ref.refresh(readingsProvider.future),
      builder: (readings) => readings.isEmpty
          ? [EmptyNote(t('portal.noReadings'), icon: Icons.bolt_outlined)]
          : [
              for (final r in readings)
                Card(
                  margin: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          Fmt.period(r.period, t.lang),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        _Line(
                          icon: Icons.bolt,
                          color: const Color(0xFFFFC107),
                          label: t('portal.electricity'),
                          unit: 'kWh',
                          line: r.electric,
                        ),
                        const Divider(),
                        _Line(
                          icon: Icons.water_drop,
                          color: const Color(0xFF17A2B8),
                          label: t('portal.water'),
                          unit: 'm³',
                          line: r.water,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
    );
  }
}

class _Line extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String unit;
  final UtilityLine line;
  const _Line({
    required this.icon,
    required this.color,
    required this.label,
    required this.unit,
    required this.line,
  });

  @override
  Widget build(BuildContext context) {
    final small = Theme.of(context).textTheme.bodySmall;
    final photo = BaseUrl.fix(line.photoUrl);
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label),
              if (line.hasReading)
                Text(
                  '${Fmt.number(line.previous)} → ${Fmt.number(line.current)} = ${Fmt.number(line.usage)} $unit',
                  style: small,
                ),
            ],
          ),
        ),
        // Meter photo taken on the 28th (signed link, opens for a short time)
        if (photo != null)
          IconButton(
            icon: const Icon(Icons.photo_camera_outlined),
            onPressed: () => showDialog(
              context: context,
              builder: (_) =>
                  Dialog(child: InteractiveViewer(child: Image.network(photo))),
            ),
          ),
        Text(
          Fmt.riel(line.amount),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
