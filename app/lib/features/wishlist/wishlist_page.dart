import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/book.dart';
import '../../providers/wishlist_provider.dart';
import '../../repositories/api_book_repository.dart';
import '../home/widgets/home_genre_filter.dart';
import 'widgets/empty_wishlist_view.dart';
import 'widgets/wishlist_card.dart';
import 'widgets/wishlist_list_tile.dart';
import 'widgets/wishlist_view_toggle.dart';

class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  late final Future<List<Book>> _booksFuture;
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _booksFuture = context.read<BookRepository>().getBooks();
  }

  @override
  Widget build(BuildContext context) {
    final wishlist = context.watch<WishlistProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Favorit Saya',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<List<Book>>(
        future: _booksFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const _MessageState(
              icon: Icons.error_outline,
              title: 'Gagal memuat wishlist',
              message: 'Silakan coba lagi.',
            );
          }

          final allBooks = snapshot.data ?? const <Book>[];
          final wishlistBooks = allBooks
              .where((book) => wishlist.contains(book.id))
              .toList();

          if (wishlistBooks.isEmpty) {
            final featuredBooks = allBooks
                .where((book) => book.isFeatured)
                .take(6)
                .toList();
            return EmptyWishlistView(popularPicks: featuredBooks);
          }

          final categories =
              wishlistBooks.map((book) => book.category).toSet().toList()
                ..sort();
          final selectedCategory = categories.contains(_selectedCategory)
              ? _selectedCategory
              : null;
          final visibleBooks = selectedCategory == null
              ? wishlistBooks
              : wishlistBooks
                    .where((book) => book.category == selectedCategory)
                    .toList();

          return Column(
            children: [
              HomeGenreFilter(
                genres: categories,
                selectedGenre: selectedCategory,
                onSelected: (category) =>
                    setState(() => _selectedCategory = category),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: WishlistViewToggle(
                    value: wishlist.viewMode,
                    onChanged: (mode) {
                      context.read<WishlistProvider>().setViewMode(mode);
                    },
                  ),
                ),
              ),
              Expanded(
                child: visibleBooks.isEmpty
                    ? const Center(
                        child: Text(
                          'Tidak ada buku di kategori ini.',
                          style: TextStyle(color: AppColors.dark),
                        ),
                      )
                    : wishlist.viewMode == WishlistViewMode.grid
                    ? _buildGrid(visibleBooks)
                    : _buildList(visibleBooks),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGrid(List<Book> books) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const sidePadding = 16.0;
        const crossAxisSpacing = 12.0;
        const mainAxisSpacing = 16.0;

        final columns = switch (constraints.maxWidth) {
          < 600 => 2,
          < 900 => 3,
          _ => 4,
        };

        // Lebar sel dihitung dari lebar layar, lalu tinggi sel = cover (2:3)
        // + tinggi detail yang sama dengan isi WishlistCard. Dengan
        // mainAxisExtent, tidak ada ruang kosong di bawah kartu.
        final itemWidth =
            (constraints.maxWidth -
                sidePadding * 2 -
                crossAxisSpacing * (columns - 1)) /
            columns;
        final itemHeight =
            itemWidth * 3 / 2 + WishlistCard.detailsHeight(context);

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(
            sidePadding,
            8,
            sidePadding,
            24,
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: crossAxisSpacing,
            mainAxisSpacing: mainAxisSpacing,
            mainAxisExtent: itemHeight,
          ),
          itemCount: books.length,
          itemBuilder: (context, index) =>
              WishlistCard(book: books[index], expand: true),
        );
      },
    );
  }

  Widget _buildList(List<Book> books) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: books.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) =>
          WishlistListTile(book: books[index], index: index),
    );
  }
}

class _MessageState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.lightBlue),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.dark),
            ),
          ],
        ),
      ),
    );
  }
}
