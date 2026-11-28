import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/models.dart';
import '../../state/app_controller.dart';
import '../../theme/app_theme.dart';
import '../common/category_dialog.dart';

Future<bool> showEditFlashcardDialog(
  BuildContext context,
  WidgetRef ref,
  FlashcardItem card,
) async {
  final questionCtrl = TextEditingController(text: card.question);
  final answerCtrl = TextEditingController(text: card.answer);
  var selectedCategoryId = card.categoryId;

  final saved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          final categories = ref.watch(appControllerProvider).categories;
          if (!categories.any((c) => c.id == selectedCategoryId) &&
              categories.isNotEmpty) {
            selectedCategoryId = categories.first.id;
          }

          return AlertDialog(
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Edytuj fiszkę',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                IconButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
              ],
            ),
            content: SizedBox(
              width: 400,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Kategoria',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () async {
                            final newName =
                                await showCreateCategoryDialog(context);
                            if (newName == null || newName.isEmpty) {
                              return;
                            }
                            final created = await ref
                                .read(appControllerProvider)
                                .createCategory(newName);
                            setModalState(() {
                              selectedCategoryId = created.id;
                            });
                          },
                          icon: const Icon(
                            Icons.add_circle_outline_rounded,
                            size: 16,
                          ),
                          label: const Text('+ Nowa kategoria'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<int>(
                      value: selectedCategoryId,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.surfaceContainerLow,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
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
                    const SizedBox(height: 14),
                    Text(
                      'Pytanie (Przód fiszki)',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: questionCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Odpowiedź (Tył fiszki)',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: answerCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Anuluj'),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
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
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop(true);
                  }
                },
                icon: const Icon(Icons.check_rounded, size: 18),
                label: const Text('Zapisz zmiany'),
              ),
            ],
          );
        },
      );
    },
  );

  return saved ?? false;
}
