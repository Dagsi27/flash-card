import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';

Future<bool> showDeleteFlashcardDialog(
  BuildContext context,
  FlashcardItem card,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Usunąć fiszkę?',
        style: Theme.of(dialogContext).textTheme.headlineSmall,
      ),
      content: Text('„${card.question}” zostanie trwale usunięta.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Anuluj'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Usuń'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
