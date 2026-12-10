import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/streak_calculator.dart';
import '../../../data/models/habit.dart';
import '../../../data/models/period_type.dart';
import '../../providers/habit_provider.dart';
import '../../widgets/activity_grid.dart';
import '../../widgets/period_chip.dart';
import '../../widgets/streak_badge.dart';
import 'edit_habit_screen.dart';

/// Tek bir alışkanlığın tüm geçmişini ve istatistiklerini gösteren detay ekranı.
class DetailScreen extends ConsumerWidget {
  const DetailScreen({super.key, required this.habitId});

  final String habitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habit = ref.watch(habitByIdProvider(habitId));

    if (habit == null) {
      return const Scaffold(
        body: Center(child: Text('Alışkanlık bulunamadı.')),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _DetailAppBar(habit: habit),
          SliverToBoxAdapter(child: _HeroCard(habit: habit)),
          SliverToBoxAdapter(child: _StatsRow(habit: habit)),
          SliverToBoxAdapter(
            child: _Section(
              title: 'Aktivite Geçmişi',
              subtitle: 'Son 5 hafta',
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.paddingM),
                child: ActivityGrid(habit: habit),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _Section(
              title: 'Haftalık Performans',
              subtitle: 'Son 8 hafta',
              child: _WeeklyBars(habit: habit),
            ),
          ),
          SliverToBoxAdapter(child: _InfoSection(habit: habit)),
          const SliverToBoxAdapter(child: SizedBox(height: 48)),
        ],
      ),
    );
  }
}

// ── Özelleştirilmiş AppBar ────────────────────────────────────────────────────

class _DetailAppBar extends ConsumerWidget {
  const _DetailAppBar({required this.habit});
  final Habit habit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;

    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      backgroundColor: cs.surface,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        // Düzenle
        IconButton(
          icon: const Icon(Icons.edit_rounded),
          tooltip: 'Düzenle',
          onPressed: () => _openEdit(context),
        ),
        // Sil
        IconButton(
          icon: Icon(Icons.delete_rounded, color: cs.error),
          tooltip: 'Sil',
          onPressed: () => _confirmDelete(context, ref),
        ),
        const SizedBox(width: AppConstants.paddingXS),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding:
            const EdgeInsets.fromLTRB(56, 0, 56, AppConstants.paddingM),
        title: Text(
          habit.name,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: cs.onSurface,
              ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        background: Container(color: cs.surface),
      ),
    );
  }

  Future<void> _openEdit(BuildContext context) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => EditHabitScreen(habit: habit),
        fullscreenDialog: true,
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    HapticFeedback.mediumImpact();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Çöp Kutusuna Taşı?'),
        content: Text(
          '"${habit.name}" çöp kutusuna taşınacak. '
          '30 gün içinde geri yükleyebilirsin.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Taşı'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await ref.read(habitListProvider.notifier).deleteHabit(habit.id);
      if (context.mounted) Navigator.of(context).pop();
    }
  }
}

// ── Hero Kart ─────────────────────────────────────────────────────────────────

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.habit});
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final now = DateTime.now();
    final isCompleted = () {
      final slot = StreakCalculator.currentSlot(habit, now);
      return slot != null && StreakCalculator.isSlotCompleted(habit, slot);
    }();
    final isBroken = StreakCalculator.isChainBroken(habit, now);

    return Padding(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [cs.primaryContainer, cs.secondaryContainer],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
        ),
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: Row(
          children: [
            StreakBadge(
              streakCount: habit.streakCount,
              isBroken: isBroken && !isCompleted,
              isCompleted: isCompleted,
              size: 88,
            ),
            const SizedBox(width: AppConstants.paddingL),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${habit.streakCount} ilmek',
                    style: tt.headlineMedium?.copyWith(
                      color: cs.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (habit.bestStreak > 0)
                    Text(
                      'Rekor: ${habit.bestStreak} ilmek',
                      style: tt.bodyMedium?.copyWith(
                        color: cs.onPrimaryContainer.withAlpha(180),
                      ),
                    ),
                  const SizedBox(height: 8),
                  PeriodChip(periodType: habit.periodType),
                  if (isBroken && !isCompleted) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.link_off_rounded,
                            size: 14, color: cs.tertiary),
                        const SizedBox(width: 4),
                        Text(
                          'Zincir kırıldı',
                          style: tt.labelSmall?.copyWith(color: cs.tertiary),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── İstatistik Satırı ─────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.habit});
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final totalDays = DateTime.now().difference(habit.startDate).inDays + 1;
    final targetDays = _countTargetDays(habit, totalDays);
    final completedCount = habit.completionDates.length;
    final rate = targetDays == 0
        ? 0.0
        : (completedCount / targetDays).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
      child: Row(
        children: [
          _StatCard(
            label: 'Toplam',
            value: '$completedCount',
            icon: Icons.check_circle_rounded,
          ),
          const SizedBox(width: AppConstants.paddingS),
          _StatCard(
            label: 'Rekor',
            value: '${habit.bestStreak}',
            icon: Icons.emoji_events_rounded,
          ),
          const SizedBox(width: AppConstants.paddingS),
          _StatCard(
            label: 'Başarı',
            value: '${(rate * 100).round()}%',
            icon: Icons.bar_chart_rounded,
          ),
          const SizedBox(width: AppConstants.paddingS),
          _StatCard(
            label: 'Gün',
            value: '$totalDays',
            icon: Icons.today_rounded,
          ),
        ],
      ),
    );
  }

  static int _countTargetDays(Habit habit, int totalDays) {
    if (habit.periodType == PeriodType.weekly && habit.weeklyDays.isNotEmpty) {
      int count = 0;
      for (int i = 0; i < totalDays; i++) {
        final d = habit.startDate.add(Duration(days: i));
        if (habit.weeklyDays.contains(d.weekday)) count++;
      }
      return count;
    }
    return totalDays;
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppConstants.paddingM,
          horizontal: AppConstants.paddingS,
        ),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          border: Border.all(color: cs.outline),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: cs.primary),
            const SizedBox(height: 4),
            Text(
              value,
              style: tt.titleLarge?.copyWith(
                color: cs.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              label,
              style: tt.labelSmall?.copyWith(
                color: cs.onSurface.withAlpha(140),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Haftalık Performans Barları ───────────────────────────────────────────────

class _WeeklyBars extends StatelessWidget {
  const _WeeklyBars({required this.habit});
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isDark = cs.brightness == Brightness.dark;

    final weeks = _buildWeeks();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: weeks.map((w) {
          final rate = w.target == 0 ? 0.0 : w.completed / w.target;
          final barColor = rate >= 1.0
              ? cs.primary
              : rate > 0
                  ? Color.lerp(
                      isDark ? AppColors.darkWarning : AppColors.warning,
                      cs.primary,
                      rate,
                    )!
                  : cs.onSurface.withAlpha(20);

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Tamamlanma sayısı (0 ise gösterme)
                  if (w.completed > 0)
                    Text(
                      '${w.completed}',
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSurface.withAlpha(160),
                        fontSize: 9,
                      ),
                    ),
                  const SizedBox(height: 2),
                  // Bar
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: rate.clamp(0.05, 1.0)),
                    duration: AppConstants.animSlow,
                    curve: Curves.easeOutCubic,
                    builder: (_, v, __) => Container(
                      height: 80 * v,
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Hafta etiketi
                  Text(
                    w.label,
                    style: tt.labelSmall?.copyWith(
                      color: cs.onSurface.withAlpha(120),
                      fontSize: 9,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  List<_WeekData> _buildWeeks() {
    const weekCount = 8;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return List.generate(weekCount, (i) {
      // Haftalar: en sol = 7 hafta önce, en sağ = bu hafta
      final weekOffset = weekCount - 1 - i;
      final weekStart = today
          .subtract(Duration(days: today.weekday - 1)) // Pazartesi
          .subtract(Duration(days: weekOffset * 7));
      final weekEnd = weekStart.add(const Duration(days: 6));

      int completed = 0;
      int target = 0;

      for (int d = 0; d < 7; d++) {
        final day = weekStart.add(Duration(days: d));
        if (day.isAfter(today)) break;
        if (day.isBefore(habit.startDate)) continue;

        final isTarget = habit.periodType == PeriodType.weekly
            ? (habit.weeklyDays.isEmpty ||
                habit.weeklyDays.contains(day.weekday))
            : true;

        if (isTarget) {
          target++;
          final done = habit.completionDates.any(
            (dt) =>
                dt.year == day.year &&
                dt.month == day.month &&
                dt.day == day.day,
          );
          if (done) completed++;
        }
      }

      final label = weekStart.month == weekEnd.month
          ? '${weekStart.day}-${weekEnd.day}\n${DateFormat('MMM', 'tr_TR').format(weekStart)}'
          : '${weekStart.day}${DateFormat('M', 'tr_TR').format(weekStart)}-'
              '${weekEnd.day}${DateFormat('M', 'tr_TR').format(weekEnd)}';

      return _WeekData(
        label: label,
        completed: completed,
        target: target,
      );
    });
  }
}

class _WeekData {
  const _WeekData({
    required this.label,
    required this.completed,
    required this.target,
  });
  final String label;
  final int completed;
  final int target;
}

// ── Bilgi Bölümü ──────────────────────────────────────────────────────────────

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.habit});
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final rows = <(IconData, String, String)>[
      (
        Icons.repeat_rounded,
        'Periyot',
        _periodLabel(habit),
      ),
      (
        Icons.calendar_today_rounded,
        'Başlangıç',
        DateFormat('d MMMM yyyy', 'tr_TR').format(habit.startDate),
      ),
      if (habit.reminderTime != null)
        (
          Icons.alarm_rounded,
          'Hatırlatıcı',
          '${habit.reminderTime!.hour.toString().padLeft(2, '0')}:'
              '${habit.reminderTime!.minute.toString().padLeft(2, '0')}',
        ),
      (
        Icons.info_outline_rounded,
        'Durum',
        habit.isActive ? 'Aktif' : 'Arşivlendi',
      ),
    ];

    return _Section(
      title: 'Bilgiler',
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
        child: Column(
          children: rows.mapIndexed((i, row) {
            return Column(
              children: [
                _InfoRow(icon: row.$1, label: row.$2, value: row.$3),
                if (i < rows.length - 1)
                  Divider(
                    height: 1,
                    indent: AppConstants.paddingL + AppConstants.iconM,
                  ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  static String _periodLabel(Habit habit) {
    return switch (habit.periodType) {
      PeriodType.daily  => 'Günlük',
      PeriodType.hourly => 'Her ${habit.intervalHours ?? 1} saatte bir',
      PeriodType.weekly => () {
          if (habit.weeklyDays.isEmpty) return 'Haftalık';
          const names = ['', 'Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
          return habit.weeklyDays.map((d) => names[d]).join(', ');
        }(),
    };
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingM,
        vertical: AppConstants.paddingM,
      ),
      child: Row(
        children: [
          Icon(icon, size: AppConstants.iconM, color: cs.primary),
          const SizedBox(width: AppConstants.paddingM),
          Text(
            label,
            style: tt.bodyMedium?.copyWith(color: cs.onSurface.withAlpha(160)),
          ),
          const Spacer(),
          Text(value, style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

// ── Bölüm Sarmalayıcısı ───────────────────────────────────────────────────────

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.subtitle});
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(
        top: AppConstants.paddingL,
        bottom: AppConstants.paddingS,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.paddingM),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  title,
                  style: tt.titleMedium?.copyWith(
                    color: cs.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(width: AppConstants.paddingS),
                  Text(
                    subtitle!,
                    style: tt.labelSmall
                        ?.copyWith(color: cs.onSurface.withAlpha(120)),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppConstants.paddingM),
          child,
        ],
      ),
    );
  }
}

// ── Dart extension yardımcısı ─────────────────────────────────────────────────

extension _IndexedMap<T> on Iterable<T> {
  Iterable<R> mapIndexed<R>(R Function(int index, T item) f) sync* {
    var i = 0;
    for (final item in this) {
      yield f(i++, item);
    }
  }
}
