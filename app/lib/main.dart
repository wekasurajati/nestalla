import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/cart_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/wishlist_provider.dart';
import 'repositories/api_book_repository.dart';
import 'features/book_detail/book_detail_provider.dart';
import 'features/checkout/checkout_repository.dart';
import 'repositories/order_repository.dart' show OrderRepository;
import 'features/review/review_repository.dart';

import 'providers/auth_provider.dart';
import 'providers/book_provider.dart';
import 'providers/address_provider.dart';
import 'repositories/auth_repository.dart';
import 'repositories/notification_repository.dart';
import 'features/orders/api_order_repository.dart';
import 'features/review/api_review_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    MultiProvider(
      providers: [
        Provider<BookRepository>(create: (_) => ApiBookRepository()),
        ChangeNotifierProvider(
          create: (_) => BookDetailProvider(ApiBookRepository()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => BookProvider(ctx.read<BookRepository>()),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(prefs, AuthRepository()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => WishlistProvider(prefs, ctx.read<AuthProvider>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => CartProvider(prefs, ctx.read<AuthProvider>()),
        ),
        Provider<CheckoutRepository>(
          create: (ctx) => ApiCheckoutRepository(ctx.read<BookRepository>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => NotificationProvider(
            ctx.read<AuthProvider>(),
            ApiNotificationRepository(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => AddressProvider()),
        Provider<OrderRepository>(
          create: (ctx) => ApiOrderRepository(ctx.read<AuthProvider>()),
        ),
        Provider<ReviewRepository>(
          create: (ctx) => ApiReviewRepository(ctx.read<AuthProvider>()),
        ),
        // Tiap orang boleh menambah provider miliknya di sini lewat PR kecil.
      ],
      child: const NestallaApp(),
    ),
  );
}

class NestallaApp extends StatelessWidget {
  const NestallaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Nestalla',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
