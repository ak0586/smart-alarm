import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_alarm/app/constants/app_strings.dart';
import 'package:smart_alarm/app/theme/app_colors.dart';
import 'package:smart_alarm/app/theme/app_spacing.dart';
import 'package:smart_alarm/app/theme/app_text_styles.dart';
import 'package:smart_alarm/core/utils/alarm_time_utils.dart';
import 'package:smart_alarm/core/utils/validators.dart';
import 'package:smart_alarm/core/widgets/app_button.dart';
import 'package:smart_alarm/core/widgets/app_overlays.dart';
import 'package:smart_alarm/core/widgets/app_text_field.dart';
import 'package:smart_alarm/features/alarms/domain/entities/alarm_entity.dart';
import 'package:smart_alarm/features/alarms/presentation/providers/alarm_provider.dart';
import 'package:smart_alarm/features/alarms/presentation/widgets/day_selector.dart';
import 'package:uuid/uuid.dart';

class AddAlarmScreen extends ConsumerStatefulWidget {
  const AddAlarmScreen({super.key});

  @override
  ConsumerState<AddAlarmScreen> createState() => _AddAlarmScreenState();
}

class _AddAlarmScreenState extends ConsumerState<AddAlarmScreen> {
  final _formKey = GlobalKey<FormState>();
  final _labelCtrl = TextEditingController();
  TimeOfDay _selectedTime = TimeOfDay.now();
  List<int> _repeatDays = [];

  @override
  void dispose() {
    _labelCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final alarm = AlarmEntity(
      id: const Uuid().v4(),
      label: _labelCtrl.text.trim(),
      hour: _selectedTime.hour,
      minute: _selectedTime.minute,
      enabled: true,
      repeatDays: _repeatDays,
      createdAt: DateTime.now(),
    );

    await ref.read(alarmCrudNotifierProvider.notifier).create(alarm);

    if (mounted) {
      showSuccessSnackBar(context, AppStrings.alarmCreated);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final crudState = ref.watch(alarmCrudNotifierProvider);
    final isLoading = crudState is AsyncLoading;

    ref.listen<AsyncValue<void>>(alarmCrudNotifierProvider, (_, state) {
      if (state is AsyncError) showErrorSnackBar(context, state.error.toString());
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.newAlarm),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                // Time picker card
                _TimePickerCard(
                  time: _selectedTime,
                  isDark: isDark,
                  onTap: _pickTime,
                ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.05),
                const SizedBox(height: AppSpacing.md),
                // Label
                AppTextField(
                  label: AppStrings.alarmLabel,
                  hint: AppStrings.alarmLabelHint,
                  controller: _labelCtrl,
                  prefixIcon: Icons.label_rounded,
                  textInputAction: TextInputAction.done,
                  validator: Validators.alarmLabel,
                  maxLength: 50,
                ).animate().fadeIn(duration: 400.ms, delay: 100.ms),
                const SizedBox(height: AppSpacing.lg),
                // Day selector
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.lightCard,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    ),
                  ),
                  child: DaySelector(
                    selectedDays: _repeatDays,
                    onChanged: (days) => setState(() => _repeatDays = days),
                  ),
                ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
                const SizedBox(height: AppSpacing.xl),
                AppPrimaryButton(
                  label: AppStrings.saveAlarm,
                  onPressed: isLoading ? null : _save,
                  isLoading: isLoading,
                  icon: Icons.check_rounded,
                ).animate().fadeIn(duration: 400.ms, delay: 300.ms),
              ],
            ),
          ),
          if (isLoading) const LoadingOverlay(),
        ],
      ),
    );
  }
}

class EditAlarmScreen extends ConsumerStatefulWidget {
  const EditAlarmScreen({super.key, required this.alarmId});

  final String alarmId;

  @override
  ConsumerState<EditAlarmScreen> createState() => _EditAlarmScreenState();
}

class _EditAlarmScreenState extends ConsumerState<EditAlarmScreen> {
  final _formKey = GlobalKey<FormState>();
  final _labelCtrl = TextEditingController();
  TimeOfDay? _selectedTime;
  List<int>? _repeatDays;
  bool _initialized = false;

  @override
  void dispose() {
    _labelCtrl.dispose();
    super.dispose();
  }

  void _initFromAlarm(AlarmEntity alarm) {
    if (_initialized) return;
    _labelCtrl.text = alarm.label;
    _selectedTime = TimeOfDay(hour: alarm.hour, minute: alarm.minute);
    _repeatDays = List<int>.from(alarm.repeatDays);
    _initialized = true;
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _save(AlarmEntity original) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final updated = original.copyWith(
      label: _labelCtrl.text.trim(),
      hour: _selectedTime!.hour,
      minute: _selectedTime!.minute,
      repeatDays: _repeatDays ?? [],
      updatedAt: DateTime.now(),
    );

    await ref.read(alarmCrudNotifierProvider.notifier).update(updated);
    if (mounted) {
      showSuccessSnackBar(context, AppStrings.alarmUpdated);
      context.pop();
    }
  }

  Future<void> _delete(String alarmId) async {
    final confirmed = await showConfirmationDialog(
      context,
      title: AppStrings.deleteAlarmTitle,
      body: AppStrings.deleteAlarmBody,
      confirmLabel: AppStrings.deleteAlarm,
      isDestructive: true,
    );
    if (confirmed && mounted) {
      await ref.read(alarmCrudNotifierProvider.notifier).delete(alarmId);
      if (mounted) {
        showSuccessSnackBar(context, AppStrings.alarmDeleted);
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final crudState = ref.watch(alarmCrudNotifierProvider);
    final isLoading = crudState is AsyncLoading;
    final alarmsAsync = ref.watch(alarmListStreamProvider);

    ref.listen<AsyncValue<void>>(alarmCrudNotifierProvider, (_, state) {
      if (state is AsyncError) showErrorSnackBar(context, state.error.toString());
    });

    return alarmsAsync.when(
      data: (alarms) {
        final alarm = alarms.where((a) => a.id == widget.alarmId).firstOrNull;
        if (alarm == null) {
          return Scaffold(
            appBar: AppBar(title: const Text(AppStrings.editAlarm)),
            body: const Center(child: Text('Alarm not found')),
          );
        }
        _initFromAlarm(alarm);

        return Scaffold(
          appBar: AppBar(
            title: const Text(AppStrings.editAlarm),
            leading: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => context.pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                onPressed: isLoading ? null : () => _delete(alarm.id),
                tooltip: AppStrings.deleteAlarm,
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
          ),
          body: Stack(
            children: [
              Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    _TimePickerCard(
                      time: _selectedTime ?? TimeOfDay(hour: alarm.hour, minute: alarm.minute),
                      isDark: isDark,
                      onTap: _pickTime,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: AppStrings.alarmLabel,
                      hint: AppStrings.alarmLabelHint,
                      controller: _labelCtrl,
                      prefixIcon: Icons.label_rounded,
                      textInputAction: TextInputAction.done,
                      validator: Validators.alarmLabel,
                      maxLength: 50,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard : AppColors.lightCard,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(
                          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                        ),
                      ),
                      child: DaySelector(
                        selectedDays: _repeatDays ?? alarm.repeatDays,
                        onChanged: (days) => setState(() => _repeatDays = days),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppPrimaryButton(
                      label: AppStrings.saveAlarm,
                      onPressed: isLoading ? null : () => _save(alarm),
                      isLoading: isLoading,
                      icon: Icons.check_rounded,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppOutlinedButton(
                      label: AppStrings.deleteAlarm,
                      onPressed: isLoading ? null : () => _delete(alarm.id),
                      icon: Icons.delete_outline_rounded,
                      isDestructive: true,
                    ),
                  ],
                ),
              ),
              if (isLoading) const LoadingOverlay(),
            ],
          ),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text(e.toString()))),
    );
  }
}

/// Tappable time display card for the Add/Edit alarm forms.
class _TimePickerCard extends StatelessWidget {
  const _TimePickerCard({
    required this.time,
    required this.isDark,
    required this.onTap,
  });

  final TimeOfDay time;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl, horizontal: AppSpacing.lg),
        decoration: BoxDecoration(
          gradient: AppColors.gradientPrimary,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              AlarmTimeUtils.formatTime(time.hour, time.minute),
              style: AppTextStyles.timeHero.copyWith(color: Colors.white),
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.touch_app_rounded, color: Colors.white70, size: 16),
                const SizedBox(width: 6),
                Text(
                  'Tap to change time',
                  style: AppTextStyles.labelMedium.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
