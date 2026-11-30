import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_header.dart';
import '../widgets/common/category_chip.dart';
import '../widgets/settings/daily_goal_section.dart';
import '../widgets/settings/daily_reminder_section.dart';
import '../widgets/settings/delete_category_dialog.dart';
import '../widgets/settings/delete_flashcard_dialog.dart';
import '../widgets/settings/edit_flashcard_dialog.dart';
import '../widgets/settings/flashcard_list_item.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  int? _filterCategoryId;

  void _showToast(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(message),
        ),
      );
  }

  Future<void> _selectDailyGoal(int goal) async {
    await ref.read(appControllerProvider).updateSettings(dailyGoal: goal);
    _showToast('Ustawiono cel dzienny: $goal fiszek');
  }

  Future<void> _toggleReminder(bool enabled) async {
    await ref
        .read(appControllerProvider)
        .updateSettings(reminderEnabled: enabled);
    final time = ref.read(appControllerProvider).settings.reminderTime;
    _showToast(
      enabled
          ? 'Codzienne przypomnienie włączone ($time)'
          : 'Codzienne przypomnienie wyłączone',
    );
  }

  Future<void> _pickReminderTime(String current) async {
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.firstOrNull ?? '8') ?? 8,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      helpText: 'Wybierz godzinę przypomnienia',
      cancelText: 'Anuluj',
      confirmText: 'Zapisz',
    );
    if (picked == null) {
      return;
    }
    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    await ref
        .read(appControllerProvider)
        .updateSettings(reminderTime: formatted, reminderEnabled: true);
    _showToast('Godzina przypomnienia ustawiona na $formatted');
  }

  Future<void> _handleEditCard(FlashcardItem card) async {
    final saved = await showEditFlashcardDialog(context, ref, card);
    if (saved) {
      _showToast('Zapisano zmiany w fiszce.');
    }
  }

  Future<void> _handleDeleteCard(FlashcardItem card) async {
    final confirmed = await showDeleteFlashcardDialog(context, card);
    if (confirmed) {
      await ref.read(appControllerProvider).removeFlashcard(card.id);
      _showToast('Usunięto fiszkę.');
    }
  }

  Future<void> _handleDeleteCategory(CategoryItem category) async {
    final confirmed = await showDeleteCategoryDialog(context, category);
    if (confirmed) {
      await ref.read(appControllerProvider).removeCategory(category.id);
      if (mounted) {
        setState(() => _filterCategoryId = null);
      }
      _showToast('Usunięto kategorię „${category.name}”.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = ref.watch(appControllerProvider);
    final settings = ctrl.settings;
    final selectedCategory = _filterCategoryId == null
        ? null
        : ctrl.categories
            .where((c) => c.id == _filterCategoryId)
            .firstOrNull;
    final filteredCards = selectedCategory == null
        ? ctrl.allFlashcards
        : ctrl.allFlashcards
            .where((c) => c.categoryId == selectedCategory.id)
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
                      DailyGoalSection(
                        dailyGoal: settings.dailyGoal,
                        onSelectGoal: _selectDailyGoal,
                      ),
                      const SizedBox(height: 20),
                      DailyReminderSection(
                        reminderEnabled: settings.reminderEnabled,
                        reminderTime: settings.reminderTime,
                        onToggle: _toggleReminder,
                        onPickTime: () =>
                            _pickReminderTime(settings.reminderTime),
                        onTestNotification: () =>
                            ref.read(appControllerProvider).sendTestReminder(),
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
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          CategoryChip(
                            label: 'Wszystkie (${ctrl.allFlashcards.length})',
                            selected: _filterCategoryId == null,
                            onTap: () =>
                                setState(() => _filterCategoryId = null),
                          ),
                          for (final cat in ctrl.categories)
                            CategoryChip(
                              label: '${cat.name} (${cat.flashcardCount})',
                              selected: selectedCategory?.id == cat.id,
                              onTap: () =>
                                  setState(() => _filterCategoryId = cat.id),
                            ),
                        ],
                      ),
                      if (selectedCategory != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.outlineVariant.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.folder_outlined,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      selectedCategory.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium,
                                    ),
                                    Text(
                                      'Liczba fiszek: ${selectedCategory.flashcardCount}',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              TextButton.icon(
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.error,
                                  backgroundColor:
                                      AppColors.error.withValues(alpha: 0.1),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () =>
                                    _handleDeleteCategory(selectedCategory),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 16,
                                ),
                                label: const Text('Usuń kategorię'),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      for (final card in filteredCards)
                        FlashcardListItem(
                          card: card,
                          onEdit: () => _handleEditCard(card),
                          onDelete: () => _handleDeleteCard(card),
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
