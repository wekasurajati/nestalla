import 'package:flutter/widgets.dart';

import '../../models/book.dart';
import '../../repositories/api_book_repository.dart';

class BookProvider extends ChangeNotifier {
  final BookRepository _repository;
  final Map<int, Book> _books = {};
  bool _isLoading = false;

  BookProvider(this._repository);

  Map<int, Book> get books => Map.unmodifiable(_books);
  bool get isLoading => _isLoading;
  int get length => _books.length;

  Book? bookOf(int id) => _books[id];

  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();
    try {
      final list = await _repository.getBooks();
      _books.clear();
      for (final b in list) {
        _books[b.id] = b;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setAll(Iterable<Book> books) {
    for (final b in books) {
      _books[b.id] = b;
    }
    notifyListeners();
  }

  void setBook(Book book) {
    _books[book.id] = book;
    notifyListeners();
  }
}
