import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';

class StudyProgressHeader extends StatelessWidget {
  final FlashcardItem? currentCard;
  final int currentIndex;
  final int totalCards;
  final VoidCallback? onShuffle;

  const StudyProgressHeader({
    super.key,
    required this.currentCard,
    required this.currentIndex,
    required this.totalCards,
    required this.onShuffle,
  });

  @override
  Widget build(BuildContext context) {
    final hasCards = totalCards > 0;
    final progress = hasCards ? (currentIndex + 1) / totalCards : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    currentCard != null
                        ? 'Temat: ${currentCard!.categoryName}'
                        : 'Brak fiszek',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
                const SizedBox(width: 8),
                if (hasCards)
                  Text(
                    'Karta ${currentIndex + 1} z $totalCards',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
            IconButton(
              tooltip: 'Przetasuj',
              onPressed: onShuffle,
              icon: const Icon(
                Icons.shuffle_rounded,
                size: 20,
                color: AppColors.outline,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: AppColors.surfaceContainerLow,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
      ],
    );
  }
}
