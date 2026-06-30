import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/habit.dart';
import '../../data/models/period_type.dart';

/// Son [dayCount] günü GitHub katkı grafiği tarzında gösteren ızgara.
///
/// Her hücre durumu:
///   • completed   → primary yeşil (koyu)
///   • target day  → uyarı turuncu (hafif — kaçırılmış)
///   • non-target  → nötr gri (hafif)
///   • future      → saydam
class ActivityGrid extends StatelessWidget {
  const ActivityGrid({
    super.key,
    required this.habit,
    this.dayCount = 35, // 5 satır × 7 sütun
  });

  final Habit habit;
  final int dayCount;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final cells = _buildCells(DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Ay etiketleri ────────────────────────────────────────────────────
        _MonthLabels(cells: cells, cs: cs),
        const SizedBox(height: 4),

        // ── Izgara (7 sütun) ─────────────────────────────────────────────────
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
          ),
          itemCount: cells.length,
          itemBuilder: (_, i) => _GridCell(cell: cells[i], cs: cs),
        ),

        const SizedBox(height: AppConstants.paddingS),

        // ── Lejant ───────────────────────────────────────────────────────────
        _Legend(cs: cs),
      ],
    );
  }

  // ── Hücre üretimi ────────────────────────────────────────────────────────────

  List<_DayCell> _buildCells(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);

    // Izgara her zaman Pazartesi başlasın
    final firstDay = today.subtract(Duration(days: dayCount - 1));
    final startMonday = firstDay.subtract(
      Duration(days: (firstDay.weekday - 1) % 7),
    );
    final totalCells =
        today.difference(startMonday).inDays + 1 + (7 - today.weekday);

    return List.generate(totalCells, (i) {
      final date = startMonday.add(Duration(days: i));
      final isFuture = date.isAfter(today);
      final isTarget = _isTargetDay(date);
      final isCompleted = _isDayCompleted(date);

      return _DayCell(
        date: date,
        isFuture: isFuture,
        isTarget: isTarget,
        isCompleted: isCompleted,
      );
    });
  }

  bool _isTargetDay(DateTime date) {
    switch (habit.periodType) {
      case PeriodType.daily:
        return !date.isBefore(habit.startDate);
      case PeriodType.weekly:
        if (date.isBefore(habit.startDate)) return false;
        return habit.weeklyDays.isEmpty ||
            habit.weeklyDays.contains(date.weekday);
      case PeriodType.hourly:
        return !date.isBefore(habit.startDate);
    }
  }

  bool _isDayCompleted(DateTime date) {
    return habit.completionDates.any(
      (d) => d.year == date.year && d.month == date.month && d.day == date.day,
    );
  }
}

// ── Hücre Modeli ─────────────────────────────────────────────────────────────

class _DayCell {
  const _DayCell({
    required this.date,
    required this.isFuture,
    required this.isTarget,
    required this.isCompleted,
  });

  final DateTime date;
  final bool isFuture;
  final bool isTarget;
  final bool isCompleted;
}

// ── Grid Hücresi Widget ───────────────────────────────────────────────────────

class _GridCell extends StatelessWidget {
  const _GridCell({required this.cell, required this.cs});
  final _DayCell cell;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    if (cell.isFuture) {
      return const SizedBox.shrink();
    }

    final Color color;
    if (cell.isCompleted) {
      color = cs.primary;
    } else if (cell.isTarget) {
      color = cs.tertiary.withAlpha(60); // kaçırılmış hedef gün
    } else {
      color = cs.onSurface.withAlpha(14); // hedef olmayan gün
    }

    return Tooltip(
      message: _label(cell.date, cell.isCompleted, cell.isTarget),
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }

  static String _label(DateTime d, bool completed, bool target) {
    final dateStr = DateFormat('d MMM', 'tr_TR').format(d);
    if (completed) return '$dateStr ✓';
    if (target) return '$dateStr (kaçırıldı)';
    return dateStr;
  }
}

// ── Ay Etiketleri ─────────────────────────────────────────────────────────────

class _MonthLabels extends StatelessWidget {
  const _MonthLabels({required this.cells, required this.cs});
  final List<_DayCell> cells;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    // Her haftanın başındaki ay adını bul
    final labels = <(int colIndex, String label)>[];
    for (int i = 0; i < cells.length; i += 7) {
      final date = cells[i].date;
      // Yeni ay başlıyorsa veya ilk kolonsa ekle
      if (i == 0 || cells[i - 7].date.month != date.month) {
        labels.add((i ~/ 7, DateFormat('MMM', 'tr_TR').format(date)));
      }
    }

    return LayoutBuilder(builder: (_, constraints) {
      final colWidth = constraints.maxWidth / (cells.length / 7);
      return SizedBox(
        height: 16,
        child: Stack(
          children: labels.map((entry) {
            return Positioned(
              left: entry.$1 * colWidth,
              child: Text(
                entry.$2,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: cs.onSurface.withAlpha(120),
                    ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }
}

// ── Lejant ────────────────────────────────────────────────────────────────────

class _Legend extends StatelessWidget {
  const _Legend({required this.cs});
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _LegendDot(color: cs.onSurface.withAlpha(14), label: 'Hedef değil'),
        const SizedBox(width: AppConstants.paddingS),
        _LegendDot(color: cs.tertiary.withAlpha(60), label: 'Kaçırıldı'),
        const SizedBox(width: AppConstants.paddingS),
        _LegendDot(color: cs.primary, label: 'Tamamlandı'),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withAlpha(120),
              ),
        ),
      ],
    );
  }
}
