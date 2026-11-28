import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/api_client.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final appControllerProvider = ChangeNotifierProvider<AppController>((ref) {
  final controller = AppController(ref.watch(apiClientProvider));
  controller.loadInitialData();
  return controller;
});

class AppController extends ChangeNotifier {
  final ApiClient _api;

  AppController(this._api);

  bool isLoading = true;
  String? errorMessage;

  List<CategoryItem> categories = [];
  List<FlashcardItem> allFlashcards = [];
  List<FlashcardItem> studyDeck = [];
  List<FlashcardItem> recentlyAdded = [];

  int? selectedStudyCategoryId;
  int currentStudyIndex = 0;

  StudyStatus studyStatus = const StudyStatus(learnedCount: 0, dailyGoal: 10);
  AppSettingsData settings = const AppSettingsData(
    dailyGoal: 10,
    reminderEnabled: true,
    reminderTime: '08:00',
  );

  Future<void> loadInitialData() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _api.fetchCategories(),
        _api.fetchFlashcards(),
        _api.fetchTodayStudy(),
        _api.fetchSettings(),
      ]);

      categories = results[0] as List<CategoryItem>;
      allFlashcards = results[1] as List<FlashcardItem>;
      studyStatus = results[2] as StudyStatus;
      settings = results[3] as AppSettingsData;

      if (recentlyAdded.isEmpty) {
        recentlyAdded = allFlashcards.take(3).toList();
      }

      _rebuildStudyDeck(resetIndex: true);
    } catch (e) {
      errorMessage = 'Nie udało się pobrać danych z serwera.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void selectStudyCategory(int? categoryId) {
    if (selectedStudyCategoryId == categoryId) {
      return;
    }
    selectedStudyCategoryId = categoryId;
    _rebuildStudyDeck(resetIndex: true);
    notifyListeners();
  }

  void _rebuildStudyDeck({required bool resetIndex}) {
    if (selectedStudyCategoryId == null) {
      studyDeck = List<FlashcardItem>.from(allFlashcards);
    } else {
      studyDeck = allFlashcards
          .where((c) => c.categoryId == selectedStudyCategoryId)
          .toList();
    }
    if (resetIndex || currentStudyIndex >= studyDeck.length) {
      currentStudyIndex = 0;
    }
  }

  void shuffleStudyDeck() {
    if (studyDeck.length <= 1) {
      return;
    }
    studyDeck = List<FlashcardItem>.from(studyDeck)..shuffle(Random());
    currentStudyIndex = 0;
    notifyListeners();
  }

  void repeatCurrentCard() {
    if (studyDeck.isEmpty) {
      return;
    }
    if (studyDeck.length > 1) {
      final card = studyDeck.removeAt(currentStudyIndex);
      studyDeck.add(card);
      if (currentStudyIndex >= studyDeck.length) {
        currentStudyIndex = 0;
      }
    }
    notifyListeners();
  }

  Future<void> markCurrentCardKnown() async {
    if (studyDeck.isEmpty) {
      return;
    }
    if (currentStudyIndex < studyDeck.length - 1) {
      currentStudyIndex++;
    } else {
      currentStudyIndex = 0;
    }
    notifyListeners();

    try {
      studyStatus = await _api.markCardLearned();
      notifyListeners();
    } catch (_) {}
  }

  Future<CategoryItem> createCategory(String name) async {
    final created = await _api.createCategory(name.trim());
    categories = await _api.fetchCategories();
    notifyListeners();
    return categories.firstWhere(
      (c) => c.id == created.id,
      orElse: () => created,
    );
  }

  Future<FlashcardItem> addFlashcard({
    required int categoryId,
    required String question,
    required String answer,
  }) async {
    final created = await _api.createFlashcard(
      categoryId: categoryId,
      question: question,
      answer: answer,
    );
    recentlyAdded = [created, ...recentlyAdded].take(5).toList();
    await _refreshCardsAndCategories();
    return created;
  }

  Future<void> editFlashcard({
    required int id,
    required int categoryId,
    required String question,
    required String answer,
  }) async {
    await _api.updateFlashcard(
      id: id,
      categoryId: categoryId,
      question: question,
      answer: answer,
    );
    await _refreshCardsAndCategories();
  }

  Future<void> removeFlashcard(int id) async {
    await _api.deleteFlashcard(id);
    recentlyAdded = recentlyAdded.where((c) => c.id != id).toList();
    await _refreshCardsAndCategories();
  }

  Future<int> importTxtContent({
    required String content,
    int? defaultCategoryId,
    String? defaultCategoryName,
  }) async {
    final imported = await _api.importTxt(
      content: content,
      defaultCategoryId: defaultCategoryId,
      defaultCategoryName: defaultCategoryName,
    );
    recentlyAdded = [...imported.reversed, ...recentlyAdded].take(5).toList();
    await _refreshCardsAndCategories();
    return imported.length;
  }

  Future<void> updateSettings({
    int? dailyGoal,
    bool? reminderEnabled,
    String? reminderTime,
  }) async {
    final next = settings.copyWith(
      dailyGoal: dailyGoal,
      reminderEnabled: reminderEnabled,
      reminderTime: reminderTime,
    );
    settings = next;
    studyStatus = StudyStatus(
      learnedCount: studyStatus.learnedCount,
      dailyGoal: next.dailyGoal,
    );
    notifyListeners();

    settings = await _api.updateSettings(next);
    studyStatus = StudyStatus(
      learnedCount: studyStatus.learnedCount,
      dailyGoal: settings.dailyGoal,
    );
    notifyListeners();
  }

  Future<void> _refreshCardsAndCategories() async {
    final results = await Future.wait([
      _api.fetchCategories(),
      _api.fetchFlashcards(),
    ]);
    categories = results[0] as List<CategoryItem>;
    allFlashcards = results[1] as List<FlashcardItem>;
    _rebuildStudyDeck(resetIndex: false);
    notifyListeners();
  }
}
