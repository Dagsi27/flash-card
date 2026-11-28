import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';

class StudyScreen extends ConsumerStatefulWidget {
  const StudyScreen({super.key});

  @override
  ConsumerState<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends ConsumerState<StudyScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flipController;
  bool _showAnswer = false;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    setState(() {
      _showAnswer = !_showAnswer;
      if (_showAnswer) {
        _flipController.forward();
      } else {
        _flipController.reverse();
      }
    });
  }

  void _resetFlip() {
    if (_showAnswer) {
      setState(() {
        _showAnswer = false;
        _flipController.reverse();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = ref.watch(appControllerProvider);
    final deck = ctrl.studyDeck;
    final hasCards = deck.isNotEmpty;
    final currentIndex = hasCards
        ? ctrl.currentStudyIndex.clamp(0, deck.length - 1)
        : 0;
    final currentCard = hasCards ? deck[currentIndex] : null;
    final progress = hasCards ? (currentIndex + 1) / deck.length : 0.0;

    return Column(
      children: [
        AppHeader(
          title: 'Fiszki Simple',
          subtitle: 'Czysta, spokojna nauka',
          studyStatus: ctrl.studyStatus,
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _CategorySelectorBar(
                      categories: ctrl.categories,
                      selectedCategoryId: ctrl.selectedStudyCategoryId,
                      totalCount: ctrl.allFlashcards.length,
                      onSelected: (categoryId) {
                        _resetFlip();
                        ctrl.selectStudyCategory(categoryId);
                      },
                    ),
                    const SizedBox(height: 12),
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
                                    ? 'Temat: ${currentCard.categoryName}'
                                    : 'Brak fiszek',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (hasCards)
                              Text(
                                'Karta ${currentIndex + 1} z ${deck.length}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                          ],
                        ),
                        IconButton(
                          tooltip: 'Przetasuj',
                          onPressed: hasCards
                              ? () {
                                  _resetFlip();
                                  ctrl.shuffleStudyDeck();
                                }
                              : null,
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
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: hasCards && currentCard != null
                          ? GestureDetector(
                              onTap: _toggleFlip,
                              child: AnimatedBuilder(
                                animation: _flipController,
                                builder: (context, _) {
                                  final angle = _flipController.value * pi;
                                  final isBack = angle > (pi / 2);
                                  return Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.identity()
                                      ..setEntry(3, 2, 0.001)
                                      ..rotateY(angle),
                                    child: isBack
                                        ? Transform(
                                            alignment: Alignment.center,
                                            transform: Matrix4.identity()
                                              ..rotateY(pi),
                                            child: _FlashcardBack(card: currentCard),
                                          )
                                        : _FlashcardFront(card: currentCard),
                                  );
                                },
                              ),
                            )
                          : _EmptyDeckState(
                              isFiltered: ctrl.selectedStudyCategoryId != null,
                              onResetFilter: () => ctrl.selectStudyCategory(null),
                            ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              backgroundColor: AppColors.surface,
                              foregroundColor: AppColors.onSurface,
                              side: const BorderSide(color: AppColors.outlineVariant),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: hasCards
                                ? () {
                                    _resetFlip();
                                    ctrl.repeatCurrentCard();
                                  }
                                : null,
                            icon: const Icon(
                              Icons.restart_alt_rounded,
                              size: 18,
                              color: AppColors.warning,
                            ),
                            label: const Text('Jeszcze raz'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.onPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: hasCards
                                ? () {
                                    _resetFlip();
                                    ctrl.markCurrentCardKnown();
                                  }
                                : null,
                            icon: const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 18,
                            ),
                            label: const Text('Już pamiętam'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CategorySelectorBar extends StatelessWidget {
  final List<CategoryItem> categories;
  final int? selectedCategoryId;
  final int totalCount;
  final ValueChanged<int?> onSelected;

  const _CategorySelectorBar({
    required this.categories,
    required this.selectedCategoryId,
    required this.totalCount,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _CategoryFilterChip(
            label: 'Wszystkie ($totalCount)',
            selected: selectedCategoryId == null,
            onTap: () => onSelected(null),
          ),
          for (final category in categories) ...[
            const SizedBox(width: 8),
            _CategoryFilterChip(
              label: '${category.name} (${category.flashcardCount})',
              selected: selectedCategoryId == category.id,
              onTap: () => onSelected(category.id),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.outlineVariant,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: selected ? AppColors.onPrimary : AppColors.onSurface,
              ),
        ),
      ),
    );
  }
}

class _FlashcardFront extends StatelessWidget {
  final FlashcardItem card;

  const _FlashcardFront({required this.card});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.6),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 28,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'PYTANIE',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.outline,
                      letterSpacing: 1.1,
                    ),
              ),
              Icon(
                Icons.touch_app_outlined,
                size: 20,
                color: AppColors.outline.withValues(alpha: 0.7),
              ),
            ],
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Text(
                  card.question,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: AppColors.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.sync_rounded, size: 18, color: AppColors.outline),
                const SizedBox(width: 6),
                Text(
                  'Dotknij, aby sprawdzić odpowiedź',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FlashcardBack extends StatelessWidget {
  final FlashcardItem card;

  const _FlashcardBack({required this.card});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 28,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ODPOWIEDŹ',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.primary,
                      letterSpacing: 1.1,
                    ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  card.categoryName,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.primary,
                      ),
                ),
              ),
            ],
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Text(
                  card.answer,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppColors.onPrimaryContainer,
                      ),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: AppColors.primary.withValues(alpha: 0.15),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.undo_rounded, size: 18, color: AppColors.primary),
                const SizedBox(width: 6),
                Text(
                  'Dotknij, aby powrócić do pytania',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.primary,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyDeckState extends StatelessWidget {
  final bool isFiltered;
  final VoidCallback onResetFilter;

  const _EmptyDeckState({
    required this.isFiltered,
    required this.onResetFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.style_outlined, size: 42, color: AppColors.outline),
          const SizedBox(height: 12),
          Text(
            isFiltered
                ? 'Brak fiszek w wybranej kategorii'
                : 'Brak fiszek do nauki',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Dodaj nową fiszkę ręcznie lub zaimportuj plik .txt w zakładce „Dodaj / TXT”.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (isFiltered) ...[
            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: onResetFilter,
              child: const Text('Pokaż wszystkie kategorie'),
            ),
          ],
        ],
      ),
    );
  }
}
