import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/utils/currency.dart';
import '../../../models/book.dart';
import '../../../providers/book_provider.dart';
import '../../../widgets/book_cover.dart';
import '../../../widgets/rating_label.dart';
import 'wishlist_remove_button.dart';

class WishlistCard extends StatelessWidget {
  static const double width = 132;

  // Tinggi tiap bagian detail dihitung di satu tempat supaya grid di
  // wishlist_page.dart memakai angka yang sama dengan isi kartu.
  static double _titleHeight(TextScaler s) => s.scale(12) * 1.3 * 2;
  static double _authorHeight(TextScaler s) => s.scale(10) * 1.3;
  static double _ratingHeight(TextScaler s) =>
      math.max(14.0, s.scale(10) * 1.3);
  static double _priceHeight(TextScaler s) => s.scale(11) * 1.3;

  /// Tinggi area di bawah cover (judul, penulis, rating, harga + jarak).
  static double detailsHeight(BuildContext context) {
    final s = MediaQuery.textScalerOf(context);
    return 8 +
        _titleHeight(s) +
        2 +
        _authorHeight(s) +
        4 +
        _ratingHeight(s) +
        4 +
        _priceHeight(s) +
        2;
  }

  final Book book;

  /// true: kartu mengisi lebar sel grid. false: lebar tetap [width].
  final bool expand;

  const WishlistCard({super.key, required this.book, this.expand = false});

  @override
  Widget build(BuildContext context) {
    final book =
        context.watch<BookProvider>().bookOf(this.book.id) ?? this.book;
    final scaler = MediaQuery.textScalerOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = expand && constraints.hasBoundedWidth
            ? constraints.maxWidth
            : width;

        return SizedBox(
          width: cardWidth,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: AppRadius.border,
              onTap: () => context.push('/book/${book.id}'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    children: [
                      BookCover(
                        image: book.image,
                        width: cardWidth,
                        height: cardWidth * 3 / 2,
                        fit: BoxFit.cover,
                      ),
                      if (book.isDiscount && book.oldPrice != null)
                        Positioned(
                          top: 8,
                          left: 8,
                          child: _DiscountBadge(book: book),
                        ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: WishlistRemoveButton(bookId: book.id, size: 28),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: _titleHeight(scaler),
                    child: Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                        color: AppColors.dark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  SizedBox(
                    height: _authorHeight(scaler),
                    child: Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        height: 1.3,
                        color: AppColors.dark.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Tinggi baris rating selalu disediakan, walau rating 0,
                  // supaya harga antar kartu tetap sejajar.
                  SizedBox(
                    height: _ratingHeight(scaler),
                    child: book.rating > 0
                        ? Align(
                            alignment: Alignment.centerLeft,
                            child: RatingLabel(
                              rating: book.rating,
                              iconSize: 12,
                              fontSize: 10,
                              color: AppColors.dark.withValues(alpha: 0.7),
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: _priceHeight(scaler),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          formatRupiah(book.sellingPrice),
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.3,
                            fontWeight: FontWeight.bold,
                            color: AppColors.navy,
                          ),
                        ),
                        if (book.isDiscount && book.oldPrice != null) ...[
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              formatRupiah(book.oldPrice!),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9,
                                height: 1.3,
                                color: AppColors.dark.withValues(alpha: 0.5),
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DiscountBadge extends StatelessWidget {
  final Book book;

  const _DiscountBadge({required this.book});

  @override
  Widget build(BuildContext context) {
    final percent = book.discountPercent;
    if (percent == 0 || book.oldPrice == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: AppRadius.border,
      ),
      child: Text(
        '-$percent%',
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: AppColors.background,
        ),
      ),
    );
  }
}
