import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/book.dart';
import '../home/widgets/home_book_card.dart';
import '../home/widgets/home_genre_filter.dart';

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
    showDragHandle: false,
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
                margin: const EdgeInsets.only(top: 8, bottom: 6),
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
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
                    ],
                  ),
            ),
            HomeGenreFilter(
              genres: genres,
              selectedGenre: _selectedGenre,
              onSelected: (genre) => setState(() => _selectedGenre = genre),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.5,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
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
