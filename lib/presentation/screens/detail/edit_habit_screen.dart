import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/habit.dart';
import '../../../data/models/period_type.dart';
import '../../providers/habit_provider.dart';
import '../../widgets/form_section.dart';
import '../../widgets/period_selector.dart';
import '../../widgets/weekday_selector.dart';

/// Mevcut bir alışkanlığı düzenleme ekranı.
/// AddHabitScreen ile aynı form bileşenlerini kullanır,
/// ancak alanları mevcut [habit] verisiyle önceden doldurur.
class EditHabitScreen extends ConsumerStatefulWidget {
  const EditHabitScreen({super.key, required this.habit});

  final Habit habit;

  @override
  ConsumerState<EditHabitScreen> createState() => _EditHabitScreenState();
}

class _EditHabitScreenState extends ConsumerState<EditHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;

  late PeriodType _periodType;
  late int _intervalHours;
  late Set<int> _weeklyDays;
  late DateTime _startDate;
  TimeOfDay? _reminderTime;
  late bool _reminderEnabled;
  late bool _smartReminderEnabled;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final h = widget.habit;
    _nameCtrl = TextEditingController(text: h.name);
    _periodType = h.periodType;
    _intervalHours = h.intervalHours ?? 2;
    _weeklyDays = h.weeklyDays.toSet();
    _startDate = h.startDate;
    _reminderEnabled = h.reminderTime != null;
    _smartReminderEnabled = h.smartReminderEnabled;
    if (h.reminderTime != null) {
      _reminderTime = TimeOfDay(
        hour: h.reminderTime!.hour,
        minute: h.reminderTime!.minute,
      );
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  // ── Kaydet ──────────────────────────────────────────────────────────────────

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.lightImpact();
      return;
    }

    if (_periodType == PeriodType.weekly && _weeklyDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('En az bir gün seçmelisiniz.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    HapticFeedback.mediumImpact();

    try {
      DateTime? reminderDt;
      if (_reminderEnabled && _reminderTime != null) {
        reminderDt = DateTime(
          2000, 1, 1,
          _reminderTime!.hour,
          _reminderTime!.minute,
        );
      }

      await ref.read(habitListProvider.notifier).updateHabit(
            widget.habit.id,
            name: _nameCtrl.text.trim(),
            periodType: _periodType,
            startDate: _startDate,
            intervalHours:
                _periodType == PeriodType.hourly ? _intervalHours : null,
            weeklyDays: _periodType == PeriodType.weekly
                ? (_weeklyDays.toList()..sort())
                : [],
            reminderTime: reminderDt,
            smartReminderEnabled: _smartReminderEnabled,
          );

      if (!mounted) return;
      Navigator.of(context).pop(true); // true → güncelleme yapıldı sinyali

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Alışkanlık güncellendi ✓'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('tr', 'TR'),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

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
        title: const Text('Düzenle'),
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
                    horizontal: AppConstants.paddingM),
              ),
              child: _isSaving
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: cs.onPrimary),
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

            FormSection(
              title: 'Alışkanlık Adı',
              child: TextFormField(
                controller: _nameCtrl,
                autofocus: true,
                maxLength: 50,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Örn: Kitap oku, Su iç...',
                  counterText: '',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Alışkanlık adı boş bırakılamaz.';
                  }
                  if (v.trim().length < 2) return 'En az 2 karakter giriniz.';
                  return null;
                },
              ),
            ),

            const _Divider(),

            FormSection(
              title: 'Periyot',
              subtitle: 'Değiştirirsen geçmiş seri sıfırlanmaz.',
              child: PeriodSelector(
                selected: _periodType,
                onChanged: (p) => setState(() => _periodType = p),
              ),
            ),

            AnimatedSize(
              duration: AppConstants.animMedium,
              curve: Curves.easeInOut,
              child: switch (_periodType) {
                PeriodType.hourly => _HourlySection(
                    intervalHours: _intervalHours,
                    onChanged: (v) => setState(() => _intervalHours = v),
                    cs: cs,
                  ),
                PeriodType.weekly => _WeeklySection(
                    selectedDays: _weeklyDays,
                    onChanged: (d) => setState(() => _weeklyDays = d),
                  ),
                PeriodType.daily => const SizedBox.shrink(),
              },
            ),

            const _Divider(),

            FormSection(
              title: 'Başlangıç Tarihi',
              child: _DateField(date: _startDate, onTap: _pickStartDate),
            ),

            const _Divider(),

            FormSection(
              title: 'Hatırlatıcı',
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
                    ? _TimeField(time: _reminderTime, onTap: _pickReminderTime)
                    : const SizedBox.shrink(),
              ),
            ),

            const _Divider(),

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
          ],
        ),
      ),
    );
  }

  String _smartSubtitle(PeriodType p) => switch (p) {
        PeriodType.hourly =>
          'Her yeni periyot başladığında bildirim alırsın (ilk slot hariç)',
        PeriodType.daily || PeriodType.weekly =>
          'Günün son 1 saatinde (23:00) hatırlatma alırsın',
      };
}

// ── Yeniden Kullanılan Küçük Widget'lar ──────────────────────────────────────

class _HourlySection extends StatelessWidget {
  const _HourlySection({
    required this.intervalHours,
    required this.onChanged,
    required this.cs,
  });
  final int intervalHours;
  final ValueChanged<int> onChanged;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return FormSection(
      title: 'Saat Aralığı',
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filled(
                onPressed: intervalHours > 1 ? () => onChanged(intervalHours - 1) : null,
                icon: const Icon(Icons.remove_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: intervalHours > 1
                      ? cs.secondaryContainer
                      : cs.surfaceContainerHighest,
                ),
              ),
              const SizedBox(width: AppConstants.paddingL),
              Text(
                '$intervalHours saat',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(color: cs.secondary),
              ),
              const SizedBox(width: AppConstants.paddingL),
              IconButton.filled(
                onPressed: intervalHours < 24 ? () => onChanged(intervalHours + 1) : null,
                icon: const Icon(Icons.add_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: intervalHours < 24
                      ? cs.secondaryContainer
                      : cs.surfaceContainerHighest,
                ),
              ),
            ],
          ),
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

class _WeeklySection extends StatelessWidget {
  const _WeeklySection({
    required this.selectedDays,
    required this.onChanged,
  });
  final Set<int> selectedDays;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    return FormSection(
      title: 'Günler',
      child: WeekdaySelector(
        selectedDays: selectedDays,
        onChanged: onChanged,
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.date, required this.onTap});
  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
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
          DateFormat('d MMMM yyyy, EEEE', 'tr_TR').format(date),
          style: Theme.of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(color: cs.onSurface),
        ),
      ),
    );
  }
}

class _TimeField extends StatelessWidget {
  const _TimeField({required this.time, required this.onTap});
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
                color: time == null
                    ? cs.onSurface.withAlpha(100)
                    : cs.onSurface,
              ),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) => Divider(
        height: AppConstants.paddingM,
        indent: AppConstants.paddingM,
        endIndent: AppConstants.paddingM,
      );
}
