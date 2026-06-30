import 'package:flutter/material.dart';
import '../../data/models/period_type.dart';

/// Alışkanlığın periyot türünü gösteren küçük renkli etiket.
class PeriodChip extends StatelessWidget {
  const PeriodChip({super.key, required this.periodType, this.compact = false});

  final PeriodType periodType;

  /// true → sadece ikon, false → ikon + metin
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (icon, color) = _style(periodType, cs);

    final bg = color.withAlpha(28);
    final fg = color;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withAlpha(60)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          if (!compact) ...[
            const SizedBox(width: 4),
            Text(
              periodType.label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ],
      ),
    );
  }

  static (IconData, Color) _style(PeriodType p, ColorScheme cs) {
    return switch (p) {
      PeriodType.daily  => (Icons.wb_sunny_rounded, cs.primary),
      PeriodType.hourly => (Icons.timer_rounded, cs.secondary),
      PeriodType.weekly => (Icons.date_range_rounded, cs.tertiary),
    };
  }
}
