// lib/apps/books/data/models/book_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class BookModel {
  final String id;
  final String kodeBuku;
  final String judulBuku;
  final int tahunTerbit;
  final String namaPenerbit;
  final String namaPengarang;
  final DateTime? createdAt;

  const BookModel({
    required this.id,
    required this.kodeBuku,
    required this.judulBuku,
    required this.tahunTerbit,
    required this.namaPenerbit,
    required this.namaPengarang,
    this.createdAt,
  });

  // ---------------------------------------------------------------------------
  // Factory Constructors
  // ---------------------------------------------------------------------------

  /// Create from Firestore DocumentSnapshot
  factory BookModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BookModel(
      id: doc.id,
      kodeBuku: data['kodeBuku'] as String? ?? '',
      judulBuku: data['judulBuku'] as String? ?? '',
      tahunTerbit: (data['tahunTerbit'] as num?)?.toInt() ?? 0,
      namaPenerbit: data['namaPenerbit'] as String? ?? '',
      namaPengarang: data['namaPengarang'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Create from local JSON (SharedPreferences cache)
  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id'] as String? ?? '',
      kodeBuku: json['kodeBuku'] as String? ?? '',
      judulBuku: json['judulBuku'] as String? ?? '',
      tahunTerbit: (json['tahunTerbit'] as num?)?.toInt() ?? 0,
      namaPenerbit: json['namaPenerbit'] as String? ?? '',
      namaPengarang: json['namaPengarang'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }

  // ---------------------------------------------------------------------------
  // Serialization
  // ---------------------------------------------------------------------------

  /// Convert to Firestore-compatible map (without id)
  Map<String, dynamic> toFirestore() {
    return {
      'kodeBuku': kodeBuku,
      'judulBuku': judulBuku,
      'tahunTerbit': tahunTerbit,
      'namaPenerbit': namaPenerbit,
      'namaPengarang': namaPengarang,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  /// Convert to JSON for local cache (with id)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kodeBuku': kodeBuku,
      'judulBuku': judulBuku,
      'tahunTerbit': tahunTerbit,
      'namaPenerbit': namaPenerbit,
      'namaPengarang': namaPengarang,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  // ---------------------------------------------------------------------------
  // Utilities
  // ---------------------------------------------------------------------------

  BookModel copyWith({
    String? id,
    String? kodeBuku,
    String? judulBuku,
    int? tahunTerbit,
    String? namaPenerbit,
    String? namaPengarang,
    DateTime? createdAt,
  }) {
    return BookModel(
      id: id ?? this.id,
      kodeBuku: kodeBuku ?? this.kodeBuku,
      judulBuku: judulBuku ?? this.judulBuku,
      tahunTerbit: tahunTerbit ?? this.tahunTerbit,
      namaPenerbit: namaPenerbit ?? this.namaPenerbit,
      namaPengarang: namaPengarang ?? this.namaPengarang,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'BookModel(id: $id, kodeBuku: $kodeBuku, judulBuku: $judulBuku, '
        'tahunTerbit: $tahunTerbit, namaPenerbit: $namaPenerbit, '
        'namaPengarang: $namaPengarang)';
  }
}
