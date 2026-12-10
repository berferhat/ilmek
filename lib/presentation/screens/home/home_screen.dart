import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../providers/habit_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/habit_card.dart';
import '../../widgets/summary_card.dart';
import '../add_habit/add_habit_screen.dart';
import '../detail/detail_screen.dart';
import '../trash/trash_screen.dart';

/// Uygulamanın ana ekranı.
///
/// Gösterdikleri:
///   • Günlük özet kartı (SummaryCard)
///   • Aktif alışkanlık listesi (HabitCard)
///   • Boş durum (EmptyStateWidget)
///   • FAB ile alışkanlık ekleme (Adım 5'te AddHabitScreen'e yönlendirir)
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(activeHabitsProvider);
    final themeNotifier = ref.read(themeModeProvider.notifier);

    return Scaffold(
      appBar: _buildAppBar(context, ref, themeNotifier),
      body: habits.isEmpty
          ? EmptyStateWidget(onAddTapped: () => _goToAddHabit(context))
          : _HabitList(habits: habits),
      floatingActionButton: habits.isNotEmpty
          ? _AddFab(onPressed: () => _goToAddHabit(context))
          : null,
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    WidgetRef ref,
    ThemeModeNotifier themeNotifier,
  ) {
    final cs = Theme.of(context).colorScheme;
    final activeCount = ref.watch(activeHabitsProvider).length;

    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('İlmek'),
          if (activeCount > 0)
            Text(
              '$activeCount / ${AppConstants.maxHabits} alışkanlık',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: cs.onSurface.withAlpha(140),
                  ),
            ),
        ],
      ),
      actions: [
        // Çöp kutusu butonu
        const _TrashButton(),
        // Tema değiştirme butonu
        IconButton(
          icon: Icon(themeNotifier.modeIcon),
          tooltip: themeNotifier.modeLabel,
          onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
        ),
        const SizedBox(width: AppConstants.paddingXS),
      ],
    );
  }

  void _goToAddHabit(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AddHabitScreen(),
        fullscreenDialog: true,
      ),
    );
  }
}

// ── Alışkanlık Listesi ───────────────────────────────────────────────────────

class _HabitList extends StatelessWidget {
  const _HabitList({required this.habits});

  final List habits;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // Özet kartı
        const SliverToBoxAdapter(child: SummaryCard()),

        // Bölüm başlığı
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.paddingM,
              AppConstants.paddingM,
              AppConstants.paddingM,
              AppConstants.paddingS,
            ),
            child: Text(
              'Alışkanlıkların',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withAlpha(160),
                  ),
            ),
          ),
        ),

        // Kart listesi
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final habit = habits[index];
              return HabitCard(
                habit: habit,
                onTap: () => _goToDetail(context, habit.id),
              );
            },
            childCount: habits.length,
          ),
        ),

        // Alt boşluk (FAB'ın üstünü kapatmaması için)
        const SliverToBoxAdapter(
          child: SizedBox(height: 96),
        ),
      ],
    );
  }

  void _goToDetail(BuildContext context, String habitId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailScreen(habitId: habitId),
      ),
    );
  }
}

// ── Çöp Kutusu Butonu ────────────────────────────────────────────────────────

class _TrashButton extends ConsumerWidget {
  const _TrashButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deletedCount = ref.watch(deletedHabitsProvider).length;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: const Icon(Icons.delete_outline_rounded),
          tooltip: 'Çöp Kutusu',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const TrashScreen()),
          ),
        ),
        if (deletedCount > 0)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.error,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$deletedCount',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onError,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ── FAB ──────────────────────────────────────────────────────────────────────

class _AddFab extends StatelessWidget {
  const _AddFab({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return FloatingActionButton.extended(
      onPressed: onPressed,
      backgroundColor: cs.primary,
      foregroundColor: cs.onPrimary,
      elevation: 4,
      icon: const Icon(Icons.add_rounded),
      label: const Text(
        'Alışkanlık Ekle',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}
