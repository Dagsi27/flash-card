import 'package:dio/dio.dart';
import '../models/models.dart';

class ApiClient {
  final Dio _dio;

  ApiClient({String? baseUrl})
      : _dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ??
                const String.fromEnvironment('API_BASE_URL', defaultValue: '/api'),
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
            headers: {'Content-Type': 'application/json'},
          ),
        );

  Future<List<CategoryItem>> fetchCategories() async {
    final res = await _dio.get<List<dynamic>>('/categories');
    final data = res.data ?? const [];
    return data
        .map((e) => CategoryItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<CategoryItem> createCategory(String name) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/categories',
      data: {'name': name},
    );
    return CategoryItem.fromJson(res.data!);
  }

  Future<List<FlashcardItem>> fetchFlashcards({int? categoryId}) async {
    final res = await _dio.get<List<dynamic>>(
      '/flashcards',
      queryParameters: categoryId != null ? {'categoryId': categoryId} : null,
    );
    final data = res.data ?? const [];
    return data
        .map((e) => FlashcardItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<FlashcardItem> createFlashcard({
    required int categoryId,
    required String question,
    required String answer,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/flashcards',
      data: {
        'categoryId': categoryId,
        'question': question,
        'answer': answer,
      },
    );
    return FlashcardItem.fromJson(res.data!);
  }

  Future<FlashcardItem> updateFlashcard({
    required int id,
    required int categoryId,
    required String question,
    required String answer,
  }) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/flashcards/$id',
      data: {
        'categoryId': categoryId,
        'question': question,
        'answer': answer,
      },
    );
    return FlashcardItem.fromJson(res.data!);
  }

  Future<void> deleteFlashcard(int id) async {
    await _dio.delete<void>('/flashcards/$id');
  }

  Future<List<FlashcardItem>> importTxt({
    required String content,
    int? defaultCategoryId,
    String? defaultCategoryName,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/import/txt',
      data: {
        'content': content,
        if (defaultCategoryId != null) 'defaultCategoryId': defaultCategoryId,
        if (defaultCategoryName != null) 'defaultCategoryName': defaultCategoryName,
      },
    );
    final list = (res.data?['flashcards'] as List<dynamic>?) ?? const [];
    return list
        .map((e) => FlashcardItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<StudyStatus> fetchTodayStudy() async {
    final res = await _dio.get<Map<String, dynamic>>('/study/today');
    return StudyStatus.fromJson(res.data!);
  }

  Future<StudyStatus> markCardLearned() async {
    final res = await _dio.post<Map<String, dynamic>>('/study/learned');
    return StudyStatus.fromJson(res.data!);
  }

  Future<AppSettingsData> fetchSettings() async {
    final res = await _dio.get<Map<String, dynamic>>('/settings');
    return AppSettingsData.fromJson(res.data!);
  }

  Future<AppSettingsData> updateSettings(AppSettingsData settings) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/settings',
      data: {
        'dailyGoal': settings.dailyGoal,
        'reminderEnabled': settings.reminderEnabled,
        'reminderTime': settings.reminderTime,
      },
    );
    return AppSettingsData.fromJson(res.data!);
  }
}
