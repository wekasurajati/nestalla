import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/book.dart';
import '../home/widgets/home_book_card.dart';

void showCatalogBottomSheet(
  BuildContext context, {
  required String title,
  required List<Book> books,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: true,
    enableDrag: true,
    showDragHandle: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(24),
        topRight: Radius.circular(24),
      ),
    ),
    builder: (context) => _CatalogBottomSheet(title: title, books: books),
  );
}

class _CatalogBottomSheet extends StatefulWidget {
  final String title;
  final List<Book> books;

  const _CatalogBottomSheet({required this.title, required this.books});

  @override
  State<_CatalogBottomSheet> createState() => _CatalogBottomSheetState();
}

class _CatalogBottomSheetState extends State<_CatalogBottomSheet> {
  String? _selectedGenre;

  List<String> _genres(List<Book> books) {
    final set = books.map((b) => b.category).toSet().toList()..sort();
    return set;
  }

  List<Book> _filteredBooks(List<Book> books) {
    if (_selectedGenre == null) return books;
    return books.where((b) => b.category == _selectedGenre).toList();
  }

  @override
  Widget build(BuildContext context) {
    final genres = _genres(widget.books);
    final filtered = _filteredBooks(widget.books);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.close,
                      color: AppColors.backCircle,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  const Text(
                    'Kategori',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _GenreChip(
                            label: 'Semua',
                            isSelected: _selectedGenre == null,
                            onTap: () => setState(() => _selectedGenre = null),
                          ),
                          ...genres.map((g) => _GenreChip(
                            label: g,
                            isSelected: _selectedGenre == g,
                            onTap: () => setState(() => _selectedGenre = g),
                          )),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.5,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final book = filtered[index];
                  return Center(
                    child: SizedBox(
                      width: HomeBookCard.width,
                      child: HomeBookCard(book: book),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GenreChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _GenreChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: isSelected,
        onSelected: (_) => onTap(),
        label: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.dark,
          ),
        ),
        backgroundColor: AppColors.grey,
        selectedColor: AppColors.navy,
        checkmarkColor: Colors.white,
        shape: const StadiumBorder(),
        side: BorderSide.none,
      ),
    );
  }
}
