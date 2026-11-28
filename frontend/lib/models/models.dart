class CategoryItem {
  final int id;
  final String name;
  final int flashcardCount;

  const CategoryItem({
    required this.id,
    required this.name,
    required this.flashcardCount,
  });

  factory CategoryItem.fromJson(Map<String, dynamic> json) {
    return CategoryItem(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      flashcardCount: (json['flashcardCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class FlashcardItem {
  final int id;
  final int categoryId;
  final String categoryName;
  final String question;
  final String answer;

  const FlashcardItem({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.question,
    required this.answer,
  });

  factory FlashcardItem.fromJson(Map<String, dynamic> json) {
    return FlashcardItem(
      id: (json['id'] as num).toInt(),
      categoryId: (json['categoryId'] as num).toInt(),
      categoryName: json['categoryName'] as String,
      question: json['question'] as String,
      answer: json['answer'] as String,
    );
  }
}

class StudyStatus {
  final int learnedCount;
  final int dailyGoal;

  const StudyStatus({
    required this.learnedCount,
    required this.dailyGoal,
  });

  factory StudyStatus.fromJson(Map<String, dynamic> json) {
    return StudyStatus(
      learnedCount: (json['learnedCount'] as num?)?.toInt() ?? 0,
      dailyGoal: (json['dailyGoal'] as num?)?.toInt() ?? 10,
    );
  }
}

class AppSettingsData {
  final int dailyGoal;
  final bool reminderEnabled;
  final String reminderTime;

  const AppSettingsData({
    required this.dailyGoal,
    required this.reminderEnabled,
    required this.reminderTime,
  });

  factory AppSettingsData.fromJson(Map<String, dynamic> json) {
    return AppSettingsData(
      dailyGoal: (json['dailyGoal'] as num?)?.toInt() ?? 10,
      reminderEnabled: json['reminderEnabled'] as bool? ?? true,
      reminderTime: json['reminderTime'] as String? ?? '08:00',
    );
  }

  AppSettingsData copyWith({
    int? dailyGoal,
    bool? reminderEnabled,
    String? reminderTime,
  }) {
    return AppSettingsData(
      dailyGoal: dailyGoal ?? this.dailyGoal,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
    );
  }
}

class ParsedTxtCard {
  final String categoryName;
  final String question;
  final String answer;

  const ParsedTxtCard({
    required this.categoryName,
    required this.question,
    required this.answer,
  });
}
