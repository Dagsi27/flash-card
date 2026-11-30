import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';

Future<bool> showDeleteCategoryDialog(
  BuildContext context,
  CategoryItem category,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Usunąć kategorię „${category.name}”?',
        style: Theme.of(dialogContext).textTheme.headlineSmall,
      ),
      content: Text(
        category.flashcardCount > 0
            ? 'Wraz z kategorią zostaną trwale usunięte wszystkie przypisane do niej fiszki (${category.flashcardCount}). Tej operacji nie można cofnąć.'
            : 'Kategoria „${category.name}” zostanie trwale usunięta.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Anuluj'),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          icon: const Icon(Icons.delete_outline_rounded, size: 18),
          label: const Text('Usuń kategorię'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
