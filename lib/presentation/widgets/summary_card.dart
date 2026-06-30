import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_constants.dart';
import '../providers/habit_provider.dart';

/// Ekranın üst kısmında tarih, tebrik ve günlük ilerlemeyi gösteren kart.
class SummaryCard extends ConsumerWidget {
  const SummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final activeHabits = ref.watch(activeHabitsProvider);
    final completedCount = ref.watch(todayCompletedCountProvider);
    final total = activeHabits.length;
    final progress = total == 0 ? 0.0 : completedCount / total;

    final now = DateTime.now();
    final dateStr = DateFormat('d MMMM, EEEE', 'tr_TR').format(now);

    final greeting = _greeting(now.hour);
    final message = _motivationMessage(completedCount, total);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.paddingM,
        AppConstants.paddingM,
        AppConstants.paddingM,
        AppConstants.paddingS,
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              cs.primaryContainer,
              cs.secondaryContainer,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
        ),
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Tarih & selamlama ──────────────────────────────────────────
            Text(
              dateStr,
              style: tt.labelSmall?.copyWith(
                color: cs.onPrimaryContainer.withAlpha(160),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              greeting,
              style: tt.headlineMedium?.copyWith(
                color: cs.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: AppConstants.paddingM),

            // ── İlerleme bar ───────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppConstants.radiusCircle),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: progress),
                      duration: AppConstants.animSlow,
                      curve: Curves.easeOutCubic,
                      builder: (_, value, __) => LinearProgressIndicator(
                        value: value,
                        minHeight: 8,
                        backgroundColor: cs.onPrimaryContainer.withAlpha(30),
                        valueColor: AlwaysStoppedAnimation(cs.primary),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppConstants.paddingM),
                Text(
                  '$completedCount / $total',
                  style: tt.labelLarge?.copyWith(
                    color: cs.onPrimaryContainer,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppConstants.paddingS),

            // ── Motivasyon mesajı ──────────────────────────────────────────
            Text(
              message,
              style: tt.bodyMedium?.copyWith(
                color: cs.onPrimaryContainer.withAlpha(180),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _greeting(int hour) {
    if (hour < 6) return 'İyi geceler 🌙';
    if (hour < 12) return 'Günaydın ☀️';
    if (hour < 18) return 'İyi öğleden sonra 🌤️';
    return 'İyi akşamlar 🌆';
  }

  static String _motivationMessage(int completed, int total) {
    if (total == 0) return 'İlk alışkanlığını ekle ve zinciri ör!';
    if (completed == 0) return 'Bugün henüz hiçbir ilmek atılmadı. Hadi başla!';
    if (completed == total) return 'Tüm ilmekler atıldı! Harika bir gün! 🎉';
    final remaining = total - completed;
    return '$remaining ilmek daha seni bekliyor.';
  }
}
