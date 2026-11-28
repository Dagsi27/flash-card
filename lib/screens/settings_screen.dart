import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  int? _filterCategoryId;

  Future<void> _pickReminderTime(String current) async {
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.firstOrNull ?? '8') ?? 8,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null) {
      return;
    }
    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    await ref.read(appControllerProvider).updateSettings(reminderTime: formatted);
  }

  Future<void> _showEditFlashcardSheet(
    FlashcardItem card,
    List<CategoryItem> categories,
  ) async {
    final questionCtrl = TextEditingController(text: card.question);
    final answerCtrl = TextEditingController(text: card.answer);
    var selectedCategoryId = card.categoryId;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Edytuj fiszkę',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<int>(
                    value: selectedCategoryId,
                    decoration: InputDecoration(
                      labelText: 'Kategoria',
                      filled: true,
                      fillColor: AppColors.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: [
                      for (final cat in categories)
                        DropdownMenuItem<int>(
                          value: cat.id,
                          child: Text(cat.name),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setModalState(() => selectedCategoryId = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: questionCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Pytanie',
                      filled: true,
                      fillColor: AppColors.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: answerCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Odpowiedź',
                      filled: true,
                      fillColor: AppColors.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () async {
                      final q = questionCtrl.text.trim();
                      final a = answerCtrl.text.trim();
                      if (q.isEmpty || a.isEmpty) {
                        return;
                      }
                      await ref.read(appControllerProvider).editFlashcard(
                            id: card.id,
                            categoryId: selectedCategoryId,
                            question: q,
                            answer: a,
                          );
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                    },
                    child: const Text('Zapisz zmiany'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = ref.watch(appControllerProvider);
    final settings = ctrl.settings;
    final filteredCards = _filterCategoryId == null
        ? ctrl.allFlashcards
        : ctrl.allFlashcards
            .where((c) => c.categoryId == _filterCategoryId)
            .toList();

    return Column(
      children: [
        AppHeader(
          title: 'Ustawienia',
          subtitle: 'Cel, przypomnienia i edycja',
          studyStatus: ctrl.studyStatus,
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.outlineVariant.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: AppColors.accent.withValues(alpha: 0.15),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.track_changes_rounded,
                                        size: 18,
                                        color: AppColors.accent,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Twój cel dzienny',
                                          style: Theme.of(context).textTheme.headlineSmall,
                                        ),
                                        Text(
                                          'Liczba fiszek każdego dnia',
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppColors.outlineVariant.withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Text(
                                    '${settings.dailyGoal} fiszek',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(color: AppColors.primary),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                for (final goal in [5, 10, 15, 20]) ...[
                                  if (goal != 5) const SizedBox(width: 8),
                                  Expanded(
                                    child: _GoalStepButton(
                                      goal: goal,
                                      selected: settings.dailyGoal == goal,
                                      onTap: () => ctrl.updateSettings(dailyGoal: goal),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.outlineVariant.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: const BoxDecoration(
                                        color: AppColors.primaryContainer,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.notifications_active_outlined,
                                        size: 18,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Codzienne przypomnienie',
                                          style: Theme.of(context).textTheme.headlineSmall,
                                        ),
                                        Text(
                                          'Delikatne powiadomienie na start dnia',
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Switch(
                                  value: settings.reminderEnabled,
                                  activeColor: AppColors.primary,
                                  onChanged: (value) =>
                                      ctrl.updateSettings(reminderEnabled: value),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Godzina przypomnienia',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: AppColors.surface,
                                    foregroundColor: AppColors.onSurface,
                                    side: const BorderSide(color: AppColors.outlineVariant),
                                  ),
                                  onPressed: () =>
                                      _pickReminderTime(settings.reminderTime),
                                  icon: const Icon(Icons.schedule_rounded, size: 16),
                                  label: Text(settings.reminderTime),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Domyślnie ustawione na godzinę 08:00 rano.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Zarządzaj i edytuj fiszki',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          Text(
                            'Łącznie ${filteredCards.length}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 34,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            ChoiceChip(
                              label: const Text('Wszystkie'),
                              selected: _filterCategoryId == null,
                              onSelected: (_) =>
                                  setState(() => _filterCategoryId = null),
                            ),
                            for (final cat in ctrl.categories) ...[
                              const SizedBox(width: 8),
                              ChoiceChip(
                                label: Text(cat.name),
                                selected: _filterCategoryId == cat.id,
                                onSelected: (_) =>
                                    setState(() => _filterCategoryId = cat.id),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final card in filteredCards)
                        Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.outlineVariant.withValues(alpha: 0.6),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryContainer,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        card.categoryName,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color: AppColors.onPrimaryContainer,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      card.question,
                                      style: Theme.of(context).textTheme.labelMedium,
                                    ),
                                    Text(
                                      card.answer,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Edytuj fiszkę',
                                onPressed: () => _showEditFlashcardSheet(
                                  card,
                                  ctrl.categories,
                                ),
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  size: 18,
                                  color: AppColors.outline,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Usuń fiszkę',
                                onPressed: () => ctrl.removeFlashcard(card.id),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: AppColors.error,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GoalStepButton extends StatelessWidget {
  final int goal;
  final bool selected;
  final VoidCallback onTap;

  const _GoalStepButton({
    required this.goal,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.outlineVariant,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          '$goal / dzień',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: selected ? AppColors.onPrimary : AppColors.onSurface,
              ),
        ),
      ),
    );
  }
}
