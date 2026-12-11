import 'package:material_ui/material_ui.dart';

/// Small coloured label: paid (green), partial / waiting (amber), unpaid / overdue (red)
enum ChipTone { good, warn, bad, info, quiet }

class StatusChip extends StatelessWidget {
  final String label;
  final ChipTone tone;

  const StatusChip(this.label, {super.key, required this.tone});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (bg, fg) = switch (tone) {
      ChipTone.good => (
        dark ? const Color(0xFF1E4D33) : const Color(0xFF28A745),
        Colors.white,
      ),
      ChipTone.warn => (const Color(0xFFFFC107), Colors.black87),
      ChipTone.bad => (scheme.error, scheme.onError),
      ChipTone.info => (
        dark ? const Color(0xFF155E6B) : const Color(0xFF17A2B8),
        Colors.white,
      ),
      ChipTone.quiet => (
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
