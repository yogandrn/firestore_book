// lib/cores/services/local_storage_service.dart

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../apps/books/data/models/book_model.dart';
import '../constants/app_constants.dart';

class LocalStorageService {
  /// Save list of books to local cache
  Future<void> cacheBooks(List<BookModel> books) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = books.map((book) => book.toJson()).toList();
      await prefs.setString(
        AppConstants.cachedBooksKey,
        jsonEncode(jsonList),
      );
    } catch (e) {
      // Silently fail — caching is best-effort
    }
  }

  /// Load list of books from local cache
  Future<List<BookModel>> getCachedBooks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(AppConstants.cachedBooksKey);
      if (jsonString == null) return [];

      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList
          .map((json) => BookModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Clear cached books
  Future<void> clearCachedBooks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.cachedBooksKey);
  }
}
