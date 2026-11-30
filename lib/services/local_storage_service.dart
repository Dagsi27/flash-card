import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import 'txt_preview_parser.dart';

class LocalStorageService {
  static const _categoriesKey = 'fc_categories_v1';
  static const _flashcardsKey = 'fc_flashcards_v1';
  static const _settingsKey = 'fc_settings_v1';
  static const _studyDayKey = 'fc_study_day_v1';
  static const _studyCountKey = 'fc_study_count_v1';
  static const _streakCountKey = 'fc_streak_count_v1';
  static const _streakLastGoalDayKey = 'fc_streak_last_goal_day_v1';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<void> ensureSeeded() async {
    final prefs = await _prefs;
    if (prefs.containsKey(_categoriesKey)) {
      return;
    }

    const categories = [
      CategoryItem(id: 1, name: 'Angielski B2', flashcardCount: 4),
      CategoryItem(id: 2, name: 'Historia', flashcardCount: 3),
      CategoryItem(id: 3, name: 'Niemiecki A1', flashcardCount: 3),
    ];

    const cards = [
      FlashcardItem(
        id: 1,
        categoryId: 1,
        categoryName: 'Angielski B2',
        question: 'Hit the nail on the head',
        answer: 'Trafić w samo sedno sprawy / mieć stuprocentową rację',
      ),
      FlashcardItem(
        id: 2,
        categoryId: 1,
        categoryName: 'Angielski B2',
        question: 'Piece of cake',
        answer: 'Coś dziecinnie łatwego, bułka z masłem',
      ),
      FlashcardItem(
        id: 3,
        categoryId: 1,
        categoryName: 'Angielski B2',
        question: 'Once in a blue moon',
        answer: 'Bardzo rzadko, od wielkiego dzwonu',
      ),
      FlashcardItem(
        id: 4,
        categoryId: 1,
        categoryName: 'Angielski B2',
        question: 'Break the ice',
        answer: 'Przełamać pierwsze lody',
      ),
      FlashcardItem(
        id: 5,
        categoryId: 2,
        categoryName: 'Historia',
        question: 'Bitwa pod Grunwaldem (data)',
        answer: '15 lipca 1410 roku',
      ),
      FlashcardItem(
        id: 6,
        categoryId: 2,
        categoryName: 'Historia',
        question: 'Chrzest Polski (rok)',
        answer: '966 rok',
      ),
      FlashcardItem(
        id: 7,
        categoryId: 2,
        categoryName: 'Historia',
        question: 'Uchwalenie Konstytucji 3 maja',
        answer: '3 maja 1791 roku',
      ),
      FlashcardItem(
        id: 8,
        categoryId: 3,
        categoryName: 'Niemiecki A1',
        question: 'Guten Morgen',
        answer: 'Dzień dobry (rano)',
      ),
      FlashcardItem(
        id: 9,
        categoryId: 3,
        categoryName: 'Niemiecki A1',
        question: 'Danke schön',
        answer: 'Dziękuję bardzo',
      ),
      FlashcardItem(
        id: 10,
        categoryId: 3,
        categoryName: 'Niemiecki A1',
        question: 'Auf Wiedersehen',
        answer: 'Do widzenia',
      ),
    ];

    await _saveCategories(categories);
    await _saveFlashcards(cards);
  }

  Future<List<CategoryItem>> fetchCategories() async {
    await ensureSeeded();
    final prefs = await _prefs;
    final rawCategories = prefs.getString(_categoriesKey);
    final cards = await fetchFlashcards();

    final list = rawCategories == null
        ? <CategoryItem>[]
        : (jsonDecode(rawCategories) as List<dynamic>)
            .map((e) => CategoryItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();

    final counts = <int, int>{};
    for (final card in cards) {
      counts[card.categoryId] = (counts[card.categoryId] ?? 0) + 1;
    }

    final withCounts = list
        .map((c) => c.copyWith(flashcardCount: counts[c.id] ?? 0))
        .toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return withCounts;
  }

  Future<CategoryItem> createCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('category_name_required');
    }

    final categories = await fetchCategories();
    final existing = categories
        .where((c) => c.name.toLowerCase() == trimmed.toLowerCase())
        .firstOrNull;
    if (existing != null) {
      return existing;
    }

    final nextId = categories.isEmpty
        ? 1
        : categories.map((c) => c.id).reduce((a, b) => a > b ? a : b) + 1;

    final created = CategoryItem(id: nextId, name: trimmed, flashcardCount: 0);
    await _saveCategories([...categories, created]);
    return created;
  }

  Future<List<FlashcardItem>> fetchFlashcards({int? categoryId}) async {
    await ensureSeeded();
    final prefs = await _prefs;
    final raw = prefs.getString(_flashcardsKey);
    final list = raw == null
        ? <FlashcardItem>[]
        : (jsonDecode(raw) as List<dynamic>)
            .map((e) => FlashcardItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();

    if (categoryId != null) {
      return list.where((c) => c.categoryId == categoryId).toList();
    }
    return list;
  }

  Future<FlashcardItem> createFlashcard({
    required int categoryId,
    required String question,
    required String answer,
  }) async {
    final categories = await fetchCategories();
    final category = categories.where((c) => c.id == categoryId).firstOrNull;
    if (category == null) {
      throw ArgumentError('category_not_found');
    }

    final cards = await fetchFlashcards();
    final nextId = cards.isEmpty
        ? 1
        : cards.map((c) => c.id).reduce((a, b) => a > b ? a : b) + 1;

    final created = FlashcardItem(
      id: nextId,
      categoryId: category.id,
      categoryName: category.name,
      question: question.trim(),
      answer: answer.trim(),
    );

    await _saveFlashcards([created, ...cards]);
    return created;
  }

  Future<FlashcardItem> updateFlashcard({
    required int id,
    required int categoryId,
    required String question,
    required String answer,
  }) async {
    final categories = await fetchCategories();
    final category = categories.where((c) => c.id == categoryId).firstOrNull;
    if (category == null) {
      throw ArgumentError('category_not_found');
    }

    final cards = await fetchFlashcards();
    FlashcardItem? updated;
    final nextCards = cards.map((card) {
      if (card.id != id) {
        return card;
      }
      updated = FlashcardItem(
        id: card.id,
        categoryId: category.id,
        categoryName: category.name,
        question: question.trim(),
        answer: answer.trim(),
      );
      return updated!;
    }).toList();

    if (updated == null) {
      throw ArgumentError('flashcard_not_found');
    }

    await _saveFlashcards(nextCards);
    return updated!;
  }

  Future<void> deleteFlashcard(int id) async {
    final cards = await fetchFlashcards();
    await _saveFlashcards(cards.where((c) => c.id != id).toList());
  }

  Future<void> deleteCategory(int categoryId) async {
    final categories = await fetchCategories();
    final cards = await fetchFlashcards();
    await _saveCategories(
      categories.where((c) => c.id != categoryId).toList(),
    );
    await _saveFlashcards(
      cards.where((c) => c.categoryId != categoryId).toList(),
    );
  }

  Future<List<FlashcardItem>> importTxt({
    required String content,
    int? defaultCategoryId,
    String? defaultCategoryName,
  }) async {
    var categories = await fetchCategories();
    CategoryItem? defaultCat;
    if (defaultCategoryId != null) {
      defaultCat = categories.where((c) => c.id == defaultCategoryId).firstOrNull;
    }

    final fallbackName = defaultCat?.name ??
        (defaultCategoryName != null && defaultCategoryName.trim().isNotEmpty
            ? defaultCategoryName.trim()
            : 'Ogólne');

    final parsed = TxtPreviewParser.parse(content, defaultCategory: fallbackName);
    if (parsed.isEmpty) {
      throw ArgumentError('txt_no_valid_flashcards_found');
    }

    final cards = await fetchFlashcards();
    var nextCardId = cards.isEmpty
        ? 1
        : cards.map((c) => c.id).reduce((a, b) => a > b ? a : b) + 1;
    var nextCatId = categories.isEmpty
        ? 1
        : categories.map((c) => c.id).reduce((a, b) => a > b ? a : b) + 1;

    final catByName = <String, CategoryItem>{
      for (final c in categories) c.name.toLowerCase(): c,
    };

    final createdCards = <FlashcardItem>[];
    for (final entry in parsed) {
      final key = entry.categoryName.toLowerCase();
      var category = catByName[key];
      if (category == null) {
        category = CategoryItem(
          id: nextCatId++,
          name: entry.categoryName,
          flashcardCount: 0,
        );
        catByName[key] = category;
      }

      createdCards.add(
        FlashcardItem(
          id: nextCardId++,
          categoryId: category.id,
          categoryName: category.name,
          question: entry.question,
          answer: entry.answer,
        ),
      );
    }

    await _saveCategories(catByName.values.toList());
    await _saveFlashcards([...createdCards.reversed, ...cards]);
    return createdCards;
  }

  Future<AppSettingsData> fetchSettings() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_settingsKey);
    if (raw == null) {
      return const AppSettingsData(
        dailyGoal: 10,
        reminderEnabled: true,
        reminderTime: '08:00',
      );
    }
    return AppSettingsData.fromJson(
      Map<String, dynamic>.from(jsonDecode(raw) as Map),
    );
  }

  Future<AppSettingsData> updateSettings(AppSettingsData settings) async {
    final prefs = await _prefs;
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
    return settings;
  }

  Future<StudyStatus> fetchTodayStudy() async {
    final prefs = await _prefs;
    final settings = await fetchSettings();
    final today = _todayIso();
    final yesterday = _yesterdayIso();
    final storedDay = prefs.getString(_studyDayKey);
    final count = storedDay == today ? (prefs.getInt(_studyCountKey) ?? 0) : 0;

    final lastGoalDay = prefs.getString(_streakLastGoalDayKey);
    var streak = prefs.getInt(_streakCountKey) ?? 0;
    if (lastGoalDay != today && lastGoalDay != yesterday) {
      streak = 0;
    }

    if (count >= settings.dailyGoal && lastGoalDay != today) {
      streak = lastGoalDay == yesterday ? streak + 1 : 1;
      await prefs.setString(_streakLastGoalDayKey, today);
      await prefs.setInt(_streakCountKey, streak);
    }

    return StudyStatus(
      learnedCount: count,
      dailyGoal: settings.dailyGoal,
      streakCount: streak,
    );
  }

  Future<StudyStatus> markCardLearned() async {
    final prefs = await _prefs;
    final settings = await fetchSettings();
    final today = _todayIso();
    final yesterday = _yesterdayIso();
    final storedDay = prefs.getString(_studyDayKey);
    final nextCount =
        (storedDay == today ? (prefs.getInt(_studyCountKey) ?? 0) : 0) + 1;

    await prefs.setString(_studyDayKey, today);
    await prefs.setInt(_studyCountKey, nextCount);

    final lastGoalDay = prefs.getString(_streakLastGoalDayKey);
    var streak = prefs.getInt(_streakCountKey) ?? 0;
    if (lastGoalDay != today && lastGoalDay != yesterday) {
      streak = 0;
    }

    if (nextCount >= settings.dailyGoal && lastGoalDay != today) {
      streak = lastGoalDay == yesterday ? streak + 1 : 1;
      await prefs.setString(_streakLastGoalDayKey, today);
      await prefs.setInt(_streakCountKey, streak);
    }

    return StudyStatus(
      learnedCount: nextCount,
      dailyGoal: settings.dailyGoal,
      streakCount: streak,
    );
  }

  Future<void> _saveCategories(List<CategoryItem> categories) async {
    final prefs = await _prefs;
    await prefs.setString(
      _categoriesKey,
      jsonEncode(categories.map((c) => c.toJson()).toList()),
    );
  }

  Future<void> _saveFlashcards(List<FlashcardItem> flashcards) async {
    final prefs = await _prefs;
    await prefs.setString(
      _flashcardsKey,
      jsonEncode(flashcards.map((c) => c.toJson()).toList()),
    );
  }

  String _todayIso() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  String _yesterdayIso() {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
  }
}
