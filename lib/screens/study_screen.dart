import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/app_controller.dart';
import '../widgets/common/app_header.dart';
import '../widgets/study/empty_deck_card.dart';
import '../widgets/study/flashcard_3d.dart';
import '../widgets/study/study_action_buttons.dart';
import '../widgets/study/study_category_bar.dart';
import '../widgets/study/study_progress_header.dart';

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
                    StudyCategoryBar(
                      categories: ctrl.categories,
                      selectedCategoryId: ctrl.selectedStudyCategoryId,
                      totalCount: ctrl.allFlashcards.length,
                      onSelected: (categoryId) {
                        _resetFlip();
                        ctrl.selectStudyCategory(categoryId);
                      },
                    ),
                    const SizedBox(height: 12),
                    StudyProgressHeader(
                      currentCard: currentCard,
                      currentIndex: currentIndex,
                      totalCards: deck.length,
                      onShuffle: hasCards
                          ? () {
                              _resetFlip();
                              ctrl.shuffleStudyDeck();
                            }
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: hasCards && currentCard != null
                          ? Flashcard3D(
                              card: currentCard,
                              flipAnimation: _flipController,
                              onTap: _toggleFlip,
                            )
                          : EmptyDeckCard(
                              isFiltered: ctrl.selectedStudyCategoryId != null,
                              onResetFilter: () =>
                                  ctrl.selectStudyCategory(null),
                            ),
                    ),
                    const SizedBox(height: 16),
                    StudyActionButtons(
                      onRepeat: hasCards
                          ? () {
                              _resetFlip();
                              ctrl.repeatCurrentCard();
                            }
                          : null,
                      onKnown: hasCards
                          ? () {
                              _resetFlip();
                              ctrl.markCurrentCardKnown();
                            }
                          : null,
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
