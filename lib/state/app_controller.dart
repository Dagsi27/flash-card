import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/local_storage_service.dart';
import '../services/reminder_notification_service.dart';

final localStorageProvider =
    Provider<LocalStorageService>((ref) => LocalStorageService());

final reminderNotificationProvider =
    Provider<ReminderNotificationService>((ref) {
  final service = ReminderNotificationService();
  ref.onDispose(service.dispose);
  return service;
});

final appControllerProvider = ChangeNotifierProvider<AppController>((ref) {
  final controller = AppController(
    ref.watch(localStorageProvider),
    ref.watch(reminderNotificationProvider),
  );
  controller.loadInitialData();
  return controller;
});

class AppController extends ChangeNotifier {
  final LocalStorageService _storage;
  final ReminderNotificationService _reminders;

  AppController(this._storage, this._reminders) {
    _reminders.onInAppReminder = (title, body) {
      pendingInAppReminder = '$title — $body';
      notifyListeners();
    };
  }

  bool isLoading = true;
  String? errorMessage;
  String? pendingInAppReminder;
  int goalCelebrationToken = 0;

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
      await _storage.ensureSeeded();
      final results = await Future.wait([
        _storage.fetchCategories(),
        _storage.fetchFlashcards(),
        _storage.fetchTodayStudy(),
        _storage.fetchSettings(),
      ]);

      categories = results[0] as List<CategoryItem>;
      allFlashcards = results[1] as List<FlashcardItem>;
      studyStatus = results[2] as StudyStatus;
      settings = results[3] as AppSettingsData;

      _reminders.syncSettings(
        settings,
        requestPermission: settings.reminderEnabled,
      );

      if (recentlyAdded.isEmpty) {
        recentlyAdded = allFlashcards.take(3).toList();
      }

      _rebuildStudyDeck(resetIndex: true);
    } catch (e) {
      errorMessage = 'Nie udało się odczytać danych lokalnych.';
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
    final wasGoalReached = studyStatus.learnedCount >= studyStatus.dailyGoal;
    if (currentStudyIndex < studyDeck.length - 1) {
      currentStudyIndex++;
    } else {
      currentStudyIndex = 0;
    }
    studyStatus = await _storage.markCardLearned();
    final isGoalReachedNow = studyStatus.learnedCount >= studyStatus.dailyGoal;
    if (!wasGoalReached && isGoalReachedNow) {
      goalCelebrationToken++;
    }
    notifyListeners();
  }

  Future<CategoryItem> createCategory(String name) async {
    final created = await _storage.createCategory(name.trim());
    categories = await _storage.fetchCategories();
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
    final created = await _storage.createFlashcard(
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
    await _storage.updateFlashcard(
      id: id,
      categoryId: categoryId,
      question: question,
      answer: answer,
    );
    await _refreshCardsAndCategories();
  }

  Future<void> removeFlashcard(int id) async {
    await _storage.deleteFlashcard(id);
    recentlyAdded = recentlyAdded.where((c) => c.id != id).toList();
    await _refreshCardsAndCategories();
  }

  Future<void> removeCategory(int categoryId) async {
    await _storage.deleteCategory(categoryId);
    recentlyAdded =
        recentlyAdded.where((c) => c.categoryId != categoryId).toList();
    if (selectedStudyCategoryId == categoryId) {
      selectedStudyCategoryId = null;
    }
    await _refreshCardsAndCategories();
  }

  Future<int> importTxtContent({
    required String content,
    int? defaultCategoryId,
    String? defaultCategoryName,
  }) async {
    final imported = await _storage.importTxt(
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
    final wasGoalReached = studyStatus.learnedCount >= studyStatus.dailyGoal;
    final next = settings.copyWith(
      dailyGoal: dailyGoal,
      reminderEnabled: reminderEnabled,
      reminderTime: reminderTime,
    );
    settings = await _storage.updateSettings(next);
    studyStatus = await _storage.fetchTodayStudy();
    final isGoalReachedNow = studyStatus.learnedCount >= studyStatus.dailyGoal;
    if (!wasGoalReached && isGoalReachedNow) {
      goalCelebrationToken++;
    }
    _reminders.syncSettings(
      settings,
      requestPermission: reminderEnabled == true || reminderTime != null,
    );
    notifyListeners();
  }

  Future<void> sendTestReminder() async {
    await _reminders.triggerNotification();
  }

  void clearPendingInAppReminder() {
    if (pendingInAppReminder == null) {
      return;
    }
    pendingInAppReminder = null;
    notifyListeners();
  }

  Future<void> _refreshCardsAndCategories() async {
    final results = await Future.wait([
      _storage.fetchCategories(),
      _storage.fetchFlashcards(),
    ]);
    categories = results[0] as List<CategoryItem>;
    allFlashcards = results[1] as List<FlashcardItem>;
    _rebuildStudyDeck(resetIndex: false);
    notifyListeners();
  }
}
