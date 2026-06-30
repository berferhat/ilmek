import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/streak_calculator.dart';
import '../../data/models/habit.dart';
import '../../data/models/period_type.dart';
import '../providers/habit_provider.dart';
import 'period_chip.dart';
import 'streak_badge.dart';

/// Tek bir alışkanlığı gösteren kart widget'ı.
///
/// - Sola kaydırma → silme onayı
/// - "İlmek At" butonu → periyot tamamlama
/// - Kart başlığına uzun basma → seçenekler menüsü (arşivle / sil)
class HabitCard extends ConsumerStatefulWidget {
  const HabitCard({
    super.key,
    required this.habit,
    this.onTap,
  });

  final Habit habit;

  /// Karta kısa basınca (detay ekranına geçiş için).
  final VoidCallback? onTap;

  @override
  ConsumerState<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends ConsumerState<HabitCard>
    with SingleTickerProviderStateMixin {
  bool _isLoading = false;

  late final AnimationController _successCtrl;
  late final Animation<double> _successScale;

  @override
  void initState() {
    super.initState();
    _successCtrl = AnimationController(
      vsync: this,
      duration: AppConstants.animMedium,
    );
    _successScale = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    super.dispose();
  }

  // ── Hesaplanan değerler ──────────────────────────────────────────────────────

  bool get _isCompleted {
    final now = DateTime.now();
    final slot = StreakCalculator.currentSlot(widget.habit, now);
    if (slot == null) return false;
    return StreakCalculator.isSlotCompleted(widget.habit, slot);
  }

  bool get _isBroken =>
      StreakCalculator.isChainBroken(widget.habit, DateTime.now());

  String get _nextSlotLabel {
    final now = DateTime.now();
    return switch (widget.habit.periodType) {
      PeriodType.daily  => _isCompleted ? 'Bugün tamamlandı' : 'Bugün',
      PeriodType.hourly => () {
          final slot = StreakCalculator.currentSlot(widget.habit, now);
          if (slot == null) return '';
          final end = slot.add(
            Duration(hours: widget.habit.intervalHours ?? 1),
          );
          final diff = end.difference(now);
          if (diff.isNegative) return 'Periyot geçti';
          final h = diff.inHours;
          final m = diff.inMinutes.remainder(60);
          return _isCompleted
              ? 'Bu periyot tamamlandı'
              : (h > 0 ? '${h}s ${m}dk kaldı' : '${m}dk kaldı');
        }(),
      PeriodType.weekly => () {
          final days = widget.habit.weeklyDays;
          if (days.isEmpty) return '';
          const names = ['', 'Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
          return days.map((d) => names[d]).join(' · ');
        }(),
    };
  }

  // ── İlmek At ────────────────────────────────────────────────────────────────

  Future<void> _onComplete() async {
    if (_isLoading || _isCompleted) return;

    setState(() => _isLoading = true);
    HapticFeedback.mediumImpact();

    try {
      final result = await ref
          .read(habitListProvider.notifier)
          .completeHabit(widget.habit.id);

      if (!mounted) return;

      await _successCtrl.forward(from: 0);
      _successCtrl.reverse();

      final message = result.isNewRecord
          ? '🏆 Yeni rekor! ${result.newStreak} ilmek'
          : '✓ ${result.newStreak} ilmek zinciri';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
    } on AlreadyCompletedException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bu periyot zaten tamamlandı.'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Uzun basma menüsü ────────────────────────────────────────────────────────

  void _showOptions() {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.radiusL),
        ),
      ),
      builder: (_) => _OptionsSheet(habit: widget.habit),
    );
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final completed = _isCompleted;
    final broken = _isBroken;

    return Dismissible(
      key: ValueKey(widget.habit.id),
      direction: DismissDirection.endToStart,
      background: _DismissBackground(cs: cs),
      confirmDismiss: (_) => _confirmDelete(context),
      onDismissed: (_) {
        ref.read(habitListProvider.notifier).deleteHabit(widget.habit.id);
      },
      child: ScaleTransition(
        scale: _successScale,
        child: GestureDetector(
          onLongPress: _showOptions,
          child: Card(
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.paddingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Üst satır: isim + chip ──────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.habit.name,
                            style: tt.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppConstants.paddingS),
                        PeriodChip(periodType: widget.habit.periodType),
                      ],
                    ),

                    const SizedBox(height: AppConstants.paddingM),

                    // ── Orta satır: rozet + bilgi ───────────────────────────
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        StreakBadge(
                          streakCount: widget.habit.streakCount,
                          isBroken: broken && !completed,
                          isCompleted: completed,
                        ),
                        const SizedBox(width: AppConstants.paddingM),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${widget.habit.streakCount} ilmek',
                                style: tt.titleLarge?.copyWith(
                                  color: completed
                                      ? cs.primary
                                      : broken
                                          ? cs.tertiary
                                          : cs.onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _nextSlotLabel,
                                style: tt.bodyMedium?.copyWith(
                                  color: cs.onSurface.withAlpha(140),
                                ),
                              ),
                              if (widget.habit.bestStreak > 0) ...[
                                const SizedBox(height: 2),
                                Text(
                                  'Rekor: ${widget.habit.bestStreak}',
                                  style: tt.labelSmall?.copyWith(
                                    color: cs.onSurface.withAlpha(100),
                                  ),
                                ),
                              ],
                              if (broken && !completed) ...[
                                const SizedBox(height: 4),
                                _BrokenChainBanner(cs: cs),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppConstants.paddingM),

                    // ── Alt: İlmek At butonu ────────────────────────────────
                    _IlmekButton(
                      isCompleted: completed,
                      isLoading: _isLoading,
                      onPressed: _onComplete,
                      cs: cs,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Alışkanlığı sil?'),
        content: Text(
          '"${widget.habit.name}" alışkanlığı ve tüm geçmişi '
          'kalıcı olarak silinecek.',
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
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }
}

// ── Alt bileşenler ───────────────────────────────────────────────────────────

class _IlmekButton extends StatelessWidget {
  const _IlmekButton({
    required this.isCompleted,
    required this.isLoading,
    required this.onPressed,
    required this.cs,
  });

  final bool isCompleted;
  final bool isLoading;
  final VoidCallback onPressed;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    if (isCompleted) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: cs.primaryContainer,
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_rounded, color: cs.primary, size: 18),
            const SizedBox(width: 8),
            Text(
              'Tamamlandı',
              style: TextStyle(
                color: cs.primary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size(double.infinity, 48),
      ),
      child: isLoading
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: cs.onPrimary,
              ),
            )
          : const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.link_rounded, size: 18),
                SizedBox(width: 8),
                Text('İlmek At'),
              ],
            ),
    );
  }
}

class _BrokenChainBanner extends StatelessWidget {
  const _BrokenChainBanner({required this.cs});
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.link_off_rounded, size: 12, color: cs.tertiary),
        const SizedBox(width: 4),
        Text(
          'Zincir kırıldı — yeniden başla!',
          style: TextStyle(
            fontSize: 11,
            color: cs.tertiary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _DismissBackground extends StatelessWidget {
  const _DismissBackground({required this.cs});
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingM,
        vertical: AppConstants.paddingS,
      ),
      decoration: BoxDecoration(
        color: cs.errorContainer,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.delete_rounded, color: cs.onErrorContainer),
          const SizedBox(height: 4),
          Text(
            'Sil',
            style: TextStyle(
              color: cs.onErrorContainer,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Seçenekler BottomSheet ───────────────────────────────────────────────────

class _OptionsSheet extends ConsumerWidget {
  const _OptionsSheet({required this.habit});
  final Habit habit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingM),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: cs.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppConstants.paddingM),
            ListTile(
              leading: Icon(Icons.archive_rounded, color: cs.secondary),
              title: const Text('Arşivle'),
              subtitle: const Text('Aktif listeden kaldır, geçmişi koru'),
              onTap: () {
                Navigator.pop(context);
                ref
                    .read(habitListProvider.notifier)
                    .deactivateHabit(habit.id);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_rounded, color: cs.error),
              title: Text('Sil', style: TextStyle(color: cs.error)),
              subtitle: const Text('Kalıcı olarak sil'),
              onTap: () async {
                Navigator.pop(context);
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Alışkanlığı sil?'),
                    content: Text(
                      '"${habit.name}" ve tüm geçmişi kalıcı olarak silinecek.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Vazgeç'),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                            backgroundColor: cs.error),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Sil'),
                      ),
                    ],
                  ),
                );
                if (confirm == true && context.mounted) {
                  ref
                      .read(habitListProvider.notifier)
                      .deleteHabit(habit.id);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
