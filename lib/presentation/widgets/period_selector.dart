import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/period_type.dart';

/// Üç periyot seçeneğini kart olarak gösteren seçici.
class PeriodSelector extends StatelessWidget {
  const PeriodSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final PeriodType selected;
  final ValueChanged<PeriodType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: PeriodType.values.map((type) {
        final isSelected = type == selected;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: type != PeriodType.values.last
                  ? AppConstants.paddingS
                  : 0,
            ),
            child: _PeriodCard(
              type: type,
              isSelected: isSelected,
              onTap: () => onChanged(type),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _PeriodCard extends StatelessWidget {
  const _PeriodCard({
    required this.type,
    required this.isSelected,
    required this.onTap,
  });

  final PeriodType type;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final (icon, color) = _iconAndColor(type, cs);
    final bgColor = isSelected ? color.withAlpha(28) : cs.surfaceContainerHighest;
    final borderColor = isSelected ? color : cs.outline;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppConstants.animFast,
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingS,
          vertical: AppConstants.paddingM,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? color : cs.onSurface.withAlpha(140), size: 26),
            const SizedBox(height: 6),
            Text(
              type.label,
              style: tt.labelLarge?.copyWith(
                color: isSelected ? color : cs.onSurface.withAlpha(160),
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _shortDesc(type),
              style: tt.labelSmall?.copyWith(
                color: isSelected
                    ? color.withAlpha(180)
                    : cs.onSurface.withAlpha(100),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  static (IconData, Color) _iconAndColor(PeriodType t, ColorScheme cs) =>
      switch (t) {
        PeriodType.daily  => (Icons.wb_sunny_rounded, cs.primary),
        PeriodType.hourly => (Icons.timer_rounded, cs.secondary),
        PeriodType.weekly => (Icons.date_range_rounded, cs.tertiary),
      };

  static String _shortDesc(PeriodType t) => switch (t) {
        PeriodType.daily  => 'Her gün',
        PeriodType.hourly => 'N saatte\nbir',
        PeriodType.weekly => 'Seçili\ngünler',
      };
}
