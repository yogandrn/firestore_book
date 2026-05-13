// lib/apps/books/view/widgets/book_form_bottom_sheet.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/book_model.dart';
import '../../provider/book_provider.dart';
import '../../../../cores/constants/app_colors.dart';
import '../../../../cores/constants/app_constants.dart';

/// Shows the bottom sheet for adding or editing a book.
///
/// Pass [book] to pre-fill the form for editing; leave null for creating.
Future<bool?> showBookFormBottomSheet(
  BuildContext context, {
  BookModel? book,
}) async {
  return await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _BookFormBottomSheet(book: book),
  );
}

class _BookFormBottomSheet extends StatefulWidget {
  final BookModel? book;

  const _BookFormBottomSheet({this.book});

  @override
  State<_BookFormBottomSheet> createState() => _BookFormBottomSheetState();
}

class _BookFormBottomSheetState extends State<_BookFormBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _kodeBukuController = TextEditingController();
  final _judulBukuController = TextEditingController();
  final _tahunTerbitController = TextEditingController();
  final _namaPenerbitController = TextEditingController();
  final _namaPengarangController = TextEditingController();

  bool get _isEditMode => widget.book != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      _kodeBukuController.text = widget.book!.kodeBuku;
      _judulBukuController.text = widget.book!.judulBuku;
      _tahunTerbitController.text = widget.book!.tahunTerbit.toString();
      _namaPenerbitController.text = widget.book!.namaPenerbit;
      _namaPengarangController.text = widget.book!.namaPengarang;
    }
  }

  @override
  void dispose() {
    _kodeBukuController.dispose();
    _judulBukuController.dispose();
    _tahunTerbitController.dispose();
    _namaPenerbitController.dispose();
    _namaPengarangController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Submit
  // ---------------------------------------------------------------------------
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<BookProvider>();

    final newBook = BookModel(
      id: _isEditMode ? widget.book!.id : const Uuid().v4(),
      kodeBuku: _kodeBukuController.text.trim(),
      judulBuku: _judulBukuController.text.trim(),
      tahunTerbit: int.parse(_tahunTerbitController.text.trim()),
      namaPenerbit: _namaPenerbitController.text.trim(),
      namaPengarang: _namaPengarangController.text.trim(),
      createdAt: _isEditMode ? widget.book!.createdAt : DateTime.now(),
    );

    final bool success = _isEditMode
        ? await provider.updateBook(newBook)
        : await provider.addBook(newBook);

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop(true);
      _showSnackBar(
        context,
        _isEditMode
            ? 'Buku berhasil diperbarui!'
            : 'Buku berhasil ditambahkan!',
        isSuccess: true,
      );
    } else {
      _showSnackBar(context, provider.errorMessage, isSuccess: false);
    }
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottomInset),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 20),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Title
              Text(
                _isEditMode ? 'Edit Buku' : 'Tambah Buku Baru',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _isEditMode
                    ? 'Ubah informasi buku di bawah ini.'
                    : 'Isi form berikut untuk menambahkan buku.',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 20),

              // Form Fields
              _buildTextField(
                controller: _kodeBukuController,
                label: AppConstants.labelKodeBuku,
                hint: 'cth. BK-001',
                icon: Icons.tag_rounded,
                validator: _requiredValidator,
              ),
              const SizedBox(height: 14),
              _buildTextField(
                controller: _judulBukuController,
                label: AppConstants.labelJudulBuku,
                hint: 'cth. Manusia Setengah Salmon',
                icon: Icons.book_rounded,
                validator: _requiredValidator,
              ),
              const SizedBox(height: 14),
              _buildTextField(
                controller: _tahunTerbitController,
                label: AppConstants.labelTahunTerbit,
                hint: 'cth. 2011',
                icon: Icons.calendar_today_rounded,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Tahun terbit wajib diisi';
                  final year = int.tryParse(v);
                  if (year == null ||
                      year < 1000 ||
                      year > DateTime.now().year) {
                    return 'Masukkan tahun yang valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              _buildTextField(
                controller: _namaPenerbitController,
                label: AppConstants.labelNamaPenerbit,
                hint: 'cth. Gramedia',
                icon: Icons.business_rounded,
                validator: _requiredValidator,
              ),
              const SizedBox(height: 14),
              _buildTextField(
                controller: _namaPengarangController,
                label: AppConstants.labelNamaPengarang,
                hint: 'cth. Raditya Dika',
                icon: Icons.person_rounded,
                validator: _requiredValidator,
              ),

              const SizedBox(height: 24),

              // Action Buttons
              Consumer<BookProvider>(
                builder: (context, provider, child) {
                  return Column(
                    children: [
                      // Save Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: provider.isActionLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: AppColors.primary
                                .withOpacity(0.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: provider.isActionLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Text(
                                  AppConstants.btnSimpan,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Cancel Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: TextButton(
                          onPressed: provider.isActionLoading
                              ? null
                              : () => Navigator.of(context).pop(),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.textSecondary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            AppConstants.btnBatal,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 14, color: AppColors.textHint),
            prefixIcon: Icon(icon, size: 18, color: AppColors.textSecondary),
            filled: true,
            fillColor: AppColors.background,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.danger),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Field ini wajib diisi';
    return null;
  }
}

// ---------------------------------------------------------------------------
// Snackbar Helper
// ---------------------------------------------------------------------------
void _showSnackBar(
  BuildContext context,
  String message, {
  required bool isSuccess,
}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(
            isSuccess ? Icons.check_circle_rounded : Icons.error_rounded,
            color: Colors.white,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(message, style: const TextStyle(fontSize: 13))),
        ],
      ),
      backgroundColor: isSuccess ? AppColors.success : AppColors.danger,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    ),
  );
}
