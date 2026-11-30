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

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'flashcardCount': flashcardCount,
      };

  CategoryItem copyWith({int? id, String? name, int? flashcardCount}) {
    return CategoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      flashcardCount: flashcardCount ?? this.flashcardCount,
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

  Map<String, dynamic> toJson() => {
        'id': id,
        'categoryId': categoryId,
        'categoryName': categoryName,
        'question': question,
        'answer': answer,
      };
}

class StudyStatus {
  final int learnedCount;
  final int dailyGoal;
  final int streakCount;

  const StudyStatus({
    required this.learnedCount,
    required this.dailyGoal,
    this.streakCount = 0,
  });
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

  Map<String, dynamic> toJson() => {
        'dailyGoal': dailyGoal,
        'reminderEnabled': reminderEnabled,
        'reminderTime': reminderTime,
      };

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
