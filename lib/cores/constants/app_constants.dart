// lib/cores/constants/app_constants.dart

class AppConstants {
  AppConstants._();

  // Firebase Collection
  static const String booksCollection = 'books';

  // SharedPreferences Keys
  static const String cachedBooksKey = 'cached_books';

  // App Text
  static const String appName = 'Book Manager';
  static const String emptyBooksMessage = 'Belum ada data buku.\nTambahkan buku baru!';
  static const String errorLoadMessage = 'Gagal memuat data buku.';
  static const String offlineBannerMessage = '📡 Mode Offline — Menampilkan data tersimpan';

  // Form Labels
  static const String labelKodeBuku = 'Kode Buku';
  static const String labelJudulBuku = 'Judul Buku';
  static const String labelTahunTerbit = 'Tahun Terbit';
  static const String labelNamaPenerbit = 'Nama Penerbit';
  static const String labelNamaPengarang = 'Nama Pengarang';

  // Button Text
  static const String btnSimpan = 'Simpan';
  static const String btnBatal = 'Batal';
  static const String btnHapus = 'Hapus';
  static const String btnTambahBuku = 'Tambah Buku';

  // Dialog Text
  static const String deleteTitle = 'Hapus Buku';
  static const String deleteMessage =
      'Apakah Anda yakin ingin menghapus buku ini? Tindakan ini tidak dapat dibatalkan.';
}
