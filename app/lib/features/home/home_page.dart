import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/book.dart';
import '../../providers/auth_provider.dart';
import '../../providers/book_provider.dart';
import 'widgets/home_book_section.dart';
import 'widgets/home_genre_filter.dart';
import 'widgets/home_header.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _selectedGenre;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<BookProvider>().loadAll();
    });
  }

  Future<void> _refresh() => context.read<BookProvider>().loadAll();

  String _username(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    if (user != null) {
      return user['username'] ?? user['full_name'] ?? 'Pengguna';
    }
    return 'Amortage';
  }

  @override
  Widget build(BuildContext context) {
    final username = _username(context);
    final provider = context.watch<BookProvider>();
    final allBooks = provider.books.values.toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: provider.isLoading && allBooks.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : _buildBody(context, username, allBooks),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, String username, List<Book> allBooks) {
    if (allBooks.isEmpty) {
      return const _MessageState(
        icon: Icons.menu_book,
        title: 'Belum ada buku',
        message: 'Katalog buku akan segera hadir.',
      );
    }

    final genres =
        allBooks.map((book) => book.category).toSet().toList()..sort();
    final selectedGenre = genres.contains(_selectedGenre)
        ? _selectedGenre
        : null;

    List<Book> filtered(Iterable<Book> books) => selectedGenre == null
        ? books.toList()
        : books
              .where((book) => book.category == selectedGenre)
              .toList();

    final featured = filtered(
      allBooks.where((book) => book.isFeatured),
    );
    final discounts = filtered(
      allBooks.where((book) => book.isDiscount),
    );
    final sortedNewest = allBooks.toList()
      ..sort(
        (a, b) =>
            (b.publishedYear ?? 0).compareTo(a.publishedYear ?? 0),
      );
    final newest = filtered(sortedNewest);
    final hasSection =
        featured.isNotEmpty ||
        discounts.isNotEmpty ||
        newest.isNotEmpty;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        HomeHeader(username: username),
        const SizedBox(height: 4),
        HomeGenreFilter(
          genres: genres,
          selectedGenre: selectedGenre,
          onSelected: (genre) => setState(() => _selectedGenre = genre),
        ),
        if (!hasSection)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Text(
              'Belum ada buku untuk genre ini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.dark),
            ),
          )
        else ...[
          HomeBookSection(title: 'Buku unggulan', books: featured),
          HomeBookSection(title: 'Penawaran Spesial', books: discounts),
          HomeBookSection(title: 'Rilis Terbaru', books: newest),
        ],
      ],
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
