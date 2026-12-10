import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/period_type.dart';
import '../../../data/repositories/habit_repository.dart';
import '../../providers/habit_provider.dart';
import '../../widgets/form_section.dart';
import '../../widgets/period_selector.dart';
import '../../widgets/weekday_selector.dart';

/// Yeni alışkanlık oluşturma ekranı.
///
/// Form alanları:
///   1. Alışkanlık adı
///   2. Periyot seçimi (Günlük / Saatlik / Haftalık)
///   3. Periyota göre ek ayarlar (saat aralığı / hafta günleri)
///   4. Başlangıç tarihi
///   5. Hatırlatıcı saati (opsiyonel)
class AddHabitScreen extends ConsumerStatefulWidget {
  const AddHabitScreen({super.key});

  @override
  ConsumerState<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends ConsumerState<AddHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _nameFocus = FocusNode();

  // Form durumu
  PeriodType _periodType = PeriodType.daily;
  int _intervalHours = 2;
  Set<int> _weeklyDays = {1, 3, 5}; // Pzt, Çar, Cum (varsayılan)
  DateTime _startDate = DateTime.now();
  TimeOfDay? _reminderTime;
  bool _reminderEnabled = false;
  bool _smartReminderEnabled = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  // ── Kaydet ──────────────────────────────────────────────────────────────────

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.lightImpact();
      return;
    }

    // Haftalık seçildiyse en az 1 gün zorunlu
    if (_periodType == PeriodType.weekly && _weeklyDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('En az bir gün seçmelisiniz.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    HapticFeedback.mediumImpact();

    try {
      // Hatırlatıcı saatini DateTime'a çevir (sadece saat+dakika önemli)
      DateTime? reminderDt;
      if (_reminderEnabled && _reminderTime != null) {
        reminderDt = DateTime(
          2000, 1, 1,
          _reminderTime!.hour,
          _reminderTime!.minute,
        );
      }

      await ref.read(habitListProvider.notifier).addHabit(
            name: _nameCtrl.text.trim(),
            periodType: _periodType,
            startDate: _startDate,
            intervalHours:
                _periodType == PeriodType.hourly ? _intervalHours : null,
            weeklyDays: _periodType == PeriodType.weekly
                ? (_weeklyDays.toList()..sort())
                : null,
            reminderTime: reminderDt,
            smartReminderEnabled: _smartReminderEnabled,
          );

      if (!mounted) return;
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${_nameCtrl.text.trim()}" eklendi 🎉'),
          duration: const Duration(seconds: 2),
        ),
      );
    } on HabitLimitException catch (e) {
      if (!mounted) return;
      _showLimitDialog(e.message);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showLimitDialog(String message) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Limit doldu'),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  String _smartSubtitle(PeriodType p) => switch (p) {
        PeriodType.hourly =>
          'Her yeni periyot başladığında bildirim alırsın (ilk slot hariç)',
        PeriodType.daily || PeriodType.weekly =>
          'Günün son 1 saatinde (23:00) hatırlatma alırsın',
      };

  // ── Tarih seçici ─────────────────────────────────────────────────────────────

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('tr', 'TR'),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  // ── Saat seçici ──────────────────────────────────────────────────────────────

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? const TimeOfDay(hour: 9, minute: 0),
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _reminderTime = picked);
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Yeni Alışkanlık'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppConstants.paddingS),
            child: FilledButton(
              onPressed: _isSaving ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size(80, 38),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.paddingM,
                ),
              ),
              child: _isSaving
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: cs.onPrimary,
                      ),
                    )
                  : const Text('Kaydet'),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 40),
          children: [
            const SizedBox(height: AppConstants.paddingS),

            // ── 1. Alışkanlık Adı ─────────────────────────────────────────
            FormSection(
              title: 'Alışkanlık Adı',
              child: TextFormField(
                controller: _nameCtrl,
                focusNode: _nameFocus,
                autofocus: true,
                maxLength: 50,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Örn: Kitap oku, Su iç, Meditasyon...',
                  counterText: '',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Alışkanlık adı boş bırakılamaz.';
                  }
                  if (v.trim().length < 2) {
                    return 'En az 2 karakter giriniz.';
                  }
                  return null;
                },
              ),
            ),

            const _Divider(),

            // ── 2. Periyot Seçimi ─────────────────────────────────────────
            FormSection(
              title: 'Periyot',
              subtitle: 'Bu alışkanlığı ne sıklıkla takip edeceksin?',
              child: PeriodSelector(
                selected: _periodType,
                onChanged: (p) => setState(() => _periodType = p),
              ),
            ),

            // ── 3. Periyota Özel Ayarlar ──────────────────────────────────
            AnimatedSize(
              duration: AppConstants.animMedium,
              curve: Curves.easeInOut,
              child: _periodType == PeriodType.hourly
                  ? _HourlySettings(
                      intervalHours: _intervalHours,
                      onChanged: (v) => setState(() => _intervalHours = v),
                    )
                  : _periodType == PeriodType.weekly
                      ? _WeeklySettings(
                          selectedDays: _weeklyDays,
                          onChanged: (d) => setState(() => _weeklyDays = d),
                        )
                      : const SizedBox.shrink(),
            ),

            const _Divider(),

            // ── 4. Başlangıç Tarihi ───────────────────────────────────────
            FormSection(
              title: 'Başlangıç Tarihi',
              child: _DatePickerField(
                date: _startDate,
                onTap: _pickStartDate,
              ),
            ),

            const _Divider(),

            // ── 5. Hatırlatıcı ────────────────────────────────────────────
            FormSection(
              title: 'Hatırlatıcı',
              subtitle: 'Günlük bildirim ile hatırlatılmak ister misin?',
              trailing: Switch(
                value: _reminderEnabled,
                activeColor: cs.primary,
                onChanged: (v) async {
                  setState(() => _reminderEnabled = v);
                  if (v && _reminderTime == null) await _pickReminderTime();
                },
              ),
              child: AnimatedSize(
                duration: AppConstants.animFast,
                child: _reminderEnabled
                    ? _TimePickerField(
                        time: _reminderTime,
                        onTap: _pickReminderTime,
                      )
                    : const SizedBox.shrink(),
              ),
            ),

            const _Divider(),

            // ── 6. Akıllı Hatırlatıcı ─────────────────────────────────────
            FormSection(
              title: 'Akıllı Hatırlatıcı',
              subtitle: _smartSubtitle(_periodType),
              trailing: Switch(
                value: _smartReminderEnabled,
                activeColor: cs.secondary,
                onChanged: (v) => setState(() => _smartReminderEnabled = v),
              ),
              child: const SizedBox.shrink(),
            ),

            const _Divider(),

            // ── Bilgi notu ────────────────────────────────────────────────
            _InfoBanner(
              activeCount:
                  ref.watch(activeHabitsProvider).length,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Periyot Özel Widget'ları ──────────────────────────────────────────────────

class _HourlySettings extends StatelessWidget {
  const _HourlySettings({
    required this.intervalHours,
    required this.onChanged,
  });

  final int intervalHours;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return FormSection(
      title: 'Saat Aralığı',
      subtitle: 'Her kaç saatte bir tamamlanacak?',
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _StepButton(
                icon: Icons.remove_rounded,
                onPressed: intervalHours > 1
                    ? () => onChanged(intervalHours - 1)
                    : null,
                cs: cs,
              ),
              const SizedBox(width: AppConstants.paddingL),
              Column(
                children: [
                  Text(
                    '$intervalHours',
                    style: tt.displayLarge?.copyWith(color: cs.secondary),
                  ),
                  Text(
                    'saat',
                    style: tt.bodyMedium?.copyWith(
                        color: cs.onSurface.withAlpha(140)),
                  ),
                ],
              ),
              const SizedBox(width: AppConstants.paddingL),
              _StepButton(
                icon: Icons.add_rounded,
                onPressed: intervalHours < 24
                    ? () => onChanged(intervalHours + 1)
                    : null,
                cs: cs,
              ),
            ],
          ),
          const SizedBox(height: AppConstants.paddingS),
          Slider(
            value: intervalHours.toDouble(),
            min: 1,
            max: 24,
            divisions: 23,
            label: '${intervalHours}s',
            activeColor: cs.secondary,
            onChanged: (v) => onChanged(v.round()),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.onPressed,
    required this.cs,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      onPressed: onPressed,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        backgroundColor:
            onPressed != null ? cs.secondaryContainer : cs.surfaceContainerHighest,
        foregroundColor:
            onPressed != null ? cs.onSecondaryContainer : cs.onSurface.withAlpha(60),
      ),
    );
  }
}

class _WeeklySettings extends StatelessWidget {
  const _WeeklySettings({
    required this.selectedDays,
    required this.onChanged,
  });

  final Set<int> selectedDays;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    return FormSection(
      title: 'Günler',
      subtitle: 'Bu alışkanlığı hangi günler takip edeceksin?',
      child: WeekdaySelector(
        selectedDays: selectedDays,
        onChanged: onChanged,
      ),
    );
  }
}

// ── Alan Widget'ları ──────────────────────────────────────────────────────────

class _DatePickerField extends StatelessWidget {
  const _DatePickerField({required this.date, required this.onTap});

  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final formatted = DateFormat('d MMMM yyyy, EEEE', 'tr_TR').format(date);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.radiusM),
      child: InputDecorator(
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.calendar_today_rounded, color: cs.primary),
          suffixIcon: Icon(Icons.chevron_right_rounded,
              color: cs.onSurface.withAlpha(120)),
        ),
        child: Text(
          formatted,
          style: Theme.of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(color: cs.onSurface),
        ),
      ),
    );
  }
}

class _TimePickerField extends StatelessWidget {
  const _TimePickerField({required this.time, required this.onTap});

  final TimeOfDay? time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final label = time == null
        ? 'Saat seç'
        : '${time!.hour.toString().padLeft(2, '0')}:'
            '${time!.minute.toString().padLeft(2, '0')}';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.radiusM),
      child: InputDecorator(
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.alarm_rounded, color: cs.primary),
          suffixIcon: Icon(Icons.chevron_right_rounded,
              color: cs.onSurface.withAlpha(120)),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: time == null ? cs.onSurface.withAlpha(100) : cs.onSurface,
              ),
        ),
      ),
    );
  }
}

// ── Yardımcı ─────────────────────────────────────────────────────────────────

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: AppConstants.paddingM,
      indent: AppConstants.paddingM,
      endIndent: AppConstants.paddingM,
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.activeCount});
  final int activeCount;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final remaining = AppConstants.maxHabits - activeCount;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingM,
        vertical: AppConstants.paddingS,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          border: Border.all(color: cs.outline),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline_rounded,
                size: 18, color: cs.onSurface.withAlpha(140)),
            const SizedBox(width: AppConstants.paddingS),
            Expanded(
              child: Text(
                remaining > 0
                    ? '$remaining alışkanlık ekleme hakkın daha var '
                        '(${AppConstants.maxHabits} maksimum).'
                    : 'Maksimum alışkanlık sayısına ulaştın.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: cs.onSurface.withAlpha(160),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
