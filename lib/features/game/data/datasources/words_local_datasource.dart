import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/word_category_model.dart';
import '../../domain/entities/word_category.dart';

abstract class WordsLocalDataSource {
  Future<List<WordCategory>> getCategories();
}

class WordsLocalDataSourceImpl implements WordsLocalDataSource {
  @override
  Future<List<WordCategory>> getCategories() async {
    final String response = await rootBundle.loadString(
      'assets/json/words.json',
    );
    final data = await json.decode(response);
    return (data['categories'] as List)
        .map((e) => WordCategoryModel.fromJson(e))
        .toList();
  }
}
