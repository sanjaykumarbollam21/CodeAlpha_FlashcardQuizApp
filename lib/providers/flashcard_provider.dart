import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database_helper.dart';
import '../models/flashcard.dart';

class FlashcardProvider extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;
  List<Flashcard> _flashcards = [];
  ThemeMode _themeMode = ThemeMode.system;
  bool _isLoading = true;

  List<Flashcard> get flashcards => List.unmodifiable(_flashcards);
  ThemeMode get themeMode => _themeMode;
  bool get isLoading => _isLoading;

  int get totalCount => _flashcards.length;
  int get knownCount => _flashcards.where((c) => c.isKnown).length;
  int get learningCount => totalCount - knownCount;

  List<String> get categories {
    final values = _flashcards.map((c) => c.category).toSet().toList()..sort();
    return values;
  }

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString('theme_mode') ?? 'system';
    _themeMode = switch (savedTheme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    _flashcards = await _database.getAllFlashcards();
    _isLoading = false;
    notifyListeners();
  }

  List<Flashcard> cardsForCategory(String category) {
    if (category == 'All') return flashcards;
    return _flashcards.where((c) => c.category == category).toList();
  }

  Future<void> addFlashcard(Flashcard card) async {
    final id = await _database.insertFlashcard(card);
    _flashcards.insert(0, card.copyWith(id: id));
    notifyListeners();
  }

  Future<void> updateFlashcard(Flashcard card) async {
    await _database.updateFlashcard(card);
    final index = _flashcards.indexWhere((c) => c.id == card.id);
    if (index != -1) _flashcards[index] = card;
    notifyListeners();
  }

  Future<void> deleteFlashcard(int id) async {
    await _database.deleteFlashcard(id);
    _flashcards.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  Future<void> toggleKnown(Flashcard card, bool known) async {
    await updateFlashcard(card.copyWith(isKnown: known));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      _ => 'system',
    };
    await prefs.setString('theme_mode', value);
    notifyListeners();
  }
}
