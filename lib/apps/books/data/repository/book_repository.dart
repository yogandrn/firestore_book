// lib/apps/books/data/repository/book_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/book_model.dart';
import '../../../../cores/constants/app_constants.dart';

abstract class BookRepositoryBase {
  Stream<List<BookModel>> getBooksStream();
  Future<void> addBook(BookModel book);
  Future<void> updateBook(BookModel book);
  Future<void> deleteBook(String id);
}

class BookRepository implements BookRepositoryBase {
  final FirebaseFirestore _firestore;

  BookRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _booksRef =>
      _firestore.collection(AppConstants.booksCollection);

  // ---------------------------------------------------------------------------
  // READ — Real-time stream, sorted by tahunTerbit descending
  // ---------------------------------------------------------------------------
  @override
  Stream<List<BookModel>> getBooksStream() {
    return _booksRef
        .orderBy('tahunTerbit', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map(BookModel.fromFirestore).toList());
  }

  // ---------------------------------------------------------------------------
  // CREATE
  // ---------------------------------------------------------------------------
  @override
  Future<void> addBook(BookModel book) async {
    await _booksRef.add(book.toFirestore());
  }

  // ---------------------------------------------------------------------------
  // UPDATE
  // ---------------------------------------------------------------------------
  @override
  Future<void> updateBook(BookModel book) async {
    await _booksRef.doc(book.id).update(book.toFirestore());
  }

  // ---------------------------------------------------------------------------
  // DELETE
  // ---------------------------------------------------------------------------
  @override
  Future<void> deleteBook(String id) async {
    await _booksRef.doc(id).delete();
  }
}
