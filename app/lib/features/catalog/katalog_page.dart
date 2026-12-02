import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/book.dart';
import '../../providers/book_provider.dart';
import '../home/widgets/home_book_section.dart';

class KatalogPage extends StatefulWidget {
  const KatalogPage({super.key});

  @override
  State<KatalogPage> createState() => _KatalogPageState();
}

class _KatalogPageState extends State<KatalogPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<BookProvider>().loadAll();
    });
  }

  List<String> _genres(List<Book> books) {
    final set = books.map((b) => b.category).toSet().toList()..sort();
    return set;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Katalog Buku',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.navy),
          onPressed: () => context.pop(),
        ),
      ),
      body: Consumer<BookProvider>(
        builder: (context, provider, child) {
          final allBooks = provider.books.values.toList();
          if (provider.isLoading && allBooks.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (allBooks.isEmpty) {
            return const Center(
              child: Text('Belum ada buku tersedia.'),
            );
          }

          final genres = _genres(allBooks);

          final Map<String, List<Book>> booksByGenre = {};
          for (final book in allBooks) {
            booksByGenre.putIfAbsent(book.category, () => []).add(book);
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: genres.length,
                  itemBuilder: (context, index) {
                    final genre = genres[index];
                    final genreBooks = booksByGenre[genre] ?? [];
                    return HomeBookSection(
                      title: genre,
                      books: genreBooks,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
