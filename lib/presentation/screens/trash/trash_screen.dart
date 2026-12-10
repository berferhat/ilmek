import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/habit.dart';
import '../../../data/models/period_type.dart';
import '../../../data/repositories/habit_repository.dart';
import '../../providers/habit_provider.dart';

class TrashScreen extends ConsumerWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deleted = ref.watch(deletedHabitsProvider);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Çöp Kutusu'),
        actions: [
          if (deleted.isNotEmpty)
            TextButton.icon(
              onPressed: () => _confirmEmptyTrash(context, ref),
              icon: const Icon(Icons.delete_sweep_rounded, size: 20),
              label: const Text('Tümünü Sil'),
              style: TextButton.styleFrom(
                foregroundColor: colors.error,
              ),
            ),
        ],
      ),
      body: deleted.isEmpty
          ? _EmptyTrash(colors: colors)
          : Column(
              children: [
                _InfoBanner(colors: colors),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppConstants.paddingM),
                    itemCount: deleted.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppConstants.paddingS),
                    itemBuilder: (context, i) =>
                        _TrashCard(habit: deleted[i]),
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _confirmEmptyTrash(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Çöp Kutusunu Boşalt'),
        content: const Text(
          'Çöp kutusundaki tüm alışkanlıklar kalıcı olarak silinecek. Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Boşalt'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(habitListProvider.notifier).emptyTrash();
    }
  }
}

// ── Bilgi Bandı ───────────────────────────────────────────────────────────────

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.colors});
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppConstants.paddingM,
        AppConstants.paddingM,
        AppConstants.paddingM,
        0,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingM,
        vertical: AppConstants.paddingS,
      ),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withOpacity(0.5),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 16, color: colors.secondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Silinen alışkanlıklar 30 gün sonra otomatik olarak kalıcı silinir.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSecondaryContainer,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Çöp Kutusu Kartı ─────────────────────────────────────────────────────────

class _TrashCard extends ConsumerWidget {
  const _TrashCard({required this.habit});
  final Habit habit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final daysLeft = _daysLeft(habit.deletedAt!);
    final isUrgent = daysLeft <= 3;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Başlık satırı
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      _PeriodLabel(periodType: habit.periodType),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _DaysLeftBadge(daysLeft: daysLeft, isUrgent: isUrgent),
              ],
            ),
            const SizedBox(height: 12),
            // Seri bilgisi
            _StatsRow(habit: habit),
            const SizedBox(height: 12),
            // Butonlar
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmPermanentDelete(context, ref),
                    icon: const Icon(Icons.delete_forever_rounded, size: 18),
                    label: const Text('Kalıcı Sil'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.error,
                      side: BorderSide(color: colors.error.withOpacity(0.5)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _restore(context, ref),
                    icon: const Icon(Icons.restore_rounded, size: 18),
                    label: const Text('Geri Yükle'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  int _daysLeft(DateTime deletedAt) {
    final expiry = deletedAt.add(const Duration(days: 30));
    final remaining = expiry.difference(DateTime.now()).inDays;
    return remaining.clamp(0, 30);
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(habitListProvider.notifier).restoreHabit(habit.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"${habit.name}" geri yüklendi.'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } on HabitLimitException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _confirmPermanentDelete(
      BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kalıcı Olarak Sil'),
        content: Text(
          '"${habit.name}" alışkanlığı kalıcı olarak silinecek. Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await ref
          .read(habitListProvider.notifier)
          .permanentDeleteHabit(habit.id);
    }
  }
}

// ── Kalan Gün Rozeti ─────────────────────────────────────────────────────────

class _DaysLeftBadge extends StatelessWidget {
  const _DaysLeftBadge({required this.daysLeft, required this.isUrgent});
  final int daysLeft;
  final bool isUrgent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bg = isUrgent
        ? colors.errorContainer
        : colors.surfaceContainerHighest;
    final fg = isUrgent ? colors.onErrorContainer : colors.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      child: Column(
        children: [
          Text(
            '$daysLeft',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.bold,
                ),
          ),
          Text(
            'gün kaldı',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}

// ── Periyot Etiketi ──────────────────────────────────────────────────────────

class _PeriodLabel extends StatelessWidget {
  const _PeriodLabel({required this.periodType});
  final PeriodType periodType;

  @override
  Widget build(BuildContext context) {
    return Text(
      periodType.label,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
    );
  }
}

// ── İstatistik Satırı ────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.habit});
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        _StatChip(
          icon: Icons.local_fire_department_rounded,
          label: '${habit.bestStreak} en iyi seri',
          color: Colors.orange,
        ),
        const SizedBox(width: 8),
        _StatChip(
          icon: Icons.check_circle_outline_rounded,
          label: '${habit.completionDates.length} tamamlama',
          color: colors.primary,
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
  });
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
        ),
      ],
    );
  }
}

// ── Boş Durum ────────────────────────────────────────────────────────────────

class _EmptyTrash extends StatelessWidget {
  const _EmptyTrash({required this.colors});
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.delete_outline_rounded,
            size: 80,
            color: colors.onSurface.withOpacity(0.2),
          ),
          const SizedBox(height: 16),
          Text(
            'Çöp kutusu boş',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colors.onSurface.withOpacity(0.4),
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Silinen alışkanlıklar burada görünür.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurface.withOpacity(0.3),
                ),
          ),
        ],
      ),
    );
  }
}
