// lib/apps/books/provider/book_provider.dart

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/models/book_model.dart';
import '../data/repository/book_repository.dart';
import '../../../cores/services/connectivity_service.dart';
import '../../../cores/services/local_storage_service.dart';

// -----------------------------------------------------------------------------
// State Enum
// -----------------------------------------------------------------------------
enum BookStatus { initial, loading, success, error }

// -----------------------------------------------------------------------------
// Provider
// -----------------------------------------------------------------------------
class BookProvider extends ChangeNotifier {
  final BookRepository _repository;
  final ConnectivityService _connectivityService;
  final LocalStorageService _localStorageService;

  BookProvider({
    required BookRepository repository,
    required ConnectivityService connectivityService,
    required LocalStorageService localStorageService,
  })  : _repository = repository,
        _connectivityService = connectivityService,
        _localStorageService = localStorageService;

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------
  BookStatus _status = BookStatus.initial;
  List<BookModel> _books = [];
  String _errorMessage = '';
  bool _isOnline = true;
  bool _isActionLoading = false; // for CUD operations

  StreamSubscription<List<BookModel>>? _booksSubscription;
  StreamSubscription<bool>? _connectivitySubscription;

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------
  BookStatus get status => _status;
  List<BookModel> get books => List.unmodifiable(_books);
  String get errorMessage => _errorMessage;
  bool get isOnline => _isOnline;
  bool get isActionLoading => _isActionLoading;
  bool get hasBooks => _books.isNotEmpty;

  // ---------------------------------------------------------------------------
  // Initialization
  // ---------------------------------------------------------------------------
  Future<void> init() async {
    _isOnline = await _connectivityService.isConnected;

    // Listen to connectivity changes
    _connectivitySubscription =
        _connectivityService.onConnectivityChanged.listen(_onConnectivityChanged);

    await _loadBooks();
  }

  Future<void> _onConnectivityChanged(bool isOnline) async {
    final wasOffline = !_isOnline;
    _isOnline = isOnline;

    if (wasOffline && isOnline) {
      // Came back online — re-subscribe to Firebase
      await _subscribeToFirestore();
    } else if (!isOnline) {
      // Went offline — cancel Firebase subscription, load from cache
      await _booksSubscription?.cancel();
      _booksSubscription = null;
      await _loadFromCache();
    }

    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Load Books (online or offline)
  // ---------------------------------------------------------------------------
  Future<void> _loadBooks() async {
    _setStatus(BookStatus.loading);

    if (_isOnline) {
      await _subscribeToFirestore();
    } else {
      await _loadFromCache();
    }
  }

  Future<void> _subscribeToFirestore() async {
    await _booksSubscription?.cancel();

    _booksSubscription = _repository.getBooksStream().listen(
      (books) async {
        _books = books;
        _setStatus(BookStatus.success);
        // Cache the latest data for offline use
        await _localStorageService.cacheBooks(books);
      },
      onError: (Object error) async {
        _errorMessage = error.toString();
        // Fallback to cache on stream error
        if (_books.isEmpty) {
          await _loadFromCache();
        } else {
          _setStatus(BookStatus.error);
        }
      },
    );
  }

  Future<void> _loadFromCache() async {
    try {
      final cached = await _localStorageService.getCachedBooks();
      _books = cached;
      _setStatus(BookStatus.success);
    } catch (e) {
      _errorMessage = 'Gagal memuat data dari cache.';
      _setStatus(BookStatus.error);
    }
  }

  // ---------------------------------------------------------------------------
  // Refresh (pull-to-refresh)
  // ---------------------------------------------------------------------------
  Future<void> refresh() async {
    _isOnline = await _connectivityService.isConnected;
    notifyListeners();
    await _loadBooks();
  }

  // ---------------------------------------------------------------------------
  // CREATE
  // ---------------------------------------------------------------------------
  Future<bool> addBook(BookModel book) async {
    if (!_isOnline) {
      _errorMessage = 'Tidak ada koneksi internet. Tambah buku memerlukan koneksi.';
      notifyListeners();
      return false;
    }

    _setActionLoading(true);
    try {
      await _repository.addBook(book);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambahkan buku: ${e.toString()}';
      notifyListeners();
      return false;
    } finally {
      _setActionLoading(false);
    }
  }

  // ---------------------------------------------------------------------------
  // UPDATE
  // ---------------------------------------------------------------------------
  Future<bool> updateBook(BookModel book) async {
    if (!_isOnline) {
      _errorMessage = 'Tidak ada koneksi internet. Edit buku memerlukan koneksi.';
      notifyListeners();
      return false;
    }

    _setActionLoading(true);
    try {
      await _repository.updateBook(book);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal mengubah buku: ${e.toString()}';
      notifyListeners();
      return false;
    } finally {
      _setActionLoading(false);
    }
  }

  // ---------------------------------------------------------------------------
  // DELETE
  // ---------------------------------------------------------------------------
  Future<bool> deleteBook(String id) async {
    if (!_isOnline) {
      _errorMessage = 'Tidak ada koneksi internet. Hapus buku memerlukan koneksi.';
      notifyListeners();
      return false;
    }

    _setActionLoading(true);
    try {
      await _repository.deleteBook(id);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus buku: ${e.toString()}';
      notifyListeners();
      return false;
    } finally {
      _setActionLoading(false);
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------
  void _setStatus(BookStatus status) {
    _status = status;
    notifyListeners();
  }

  void _setActionLoading(bool value) {
    _isActionLoading = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Dispose
  // ---------------------------------------------------------------------------
  @override
  void dispose() {
    _booksSubscription?.cancel();
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
