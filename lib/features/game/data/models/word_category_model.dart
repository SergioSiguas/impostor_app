import '../../domain/entities/word_category.dart';

class WordCategoryModel extends WordCategory {
  const WordCategoryModel({required super.name, required super.words});

  factory WordCategoryModel.fromJson(Map<String, dynamic> json) {
    return WordCategoryModel(
      name: json['name'],
      words: List<String>.from(json['words']),
    );
  }
}
