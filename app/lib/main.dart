import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/cart_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/order_provider.dart';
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

int _debugCounter = 0;
void dprint(String msg) {
  _debugCounter++;
  debugPrint('[DEBUG $_debugCounter] $msg');
}

Future<void> main() async {
  dprint('1. main() mulai');
  WidgetsFlutterBinding.ensureInitialized();
  dprint('2. WidgetsFlutterBinding.ensureInitialized()');

  FlutterError.onError = (FlutterErrorDetails details) {
    dprint('3. FlutterError.onError: ${details.exception}');
    if (kDebugMode) {
      debugPrint(details.toString());
    }
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    dprint('4. PlatformDispatcher.instance.onError: $error');
    dprint('   StackTrace: $stack');
    return true;
  };

  ErrorWidget.builder = (FlutterErrorDetails details) {
    dprint('5. ErrorWidget.builder: ${details.exception}');
    return Material(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 60),
            const SizedBox(height: 16),
            Text('Terjadi kesalahan: ${details.exception}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                dprint('6. Tombol Coba Lagi diklik');
              },
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  };

  runZonedGuarded<Future<void>>(() async {
    dprint('7. runZonedGuarded dimulai');
    final prefs = await SharedPreferences.getInstance();
    dprint('8. SharedPreferences siap');

    final bookRepo = ApiBookRepository();
    dprint('9. BookRepository instance dibuat (single)');

    runApp(
      MultiProvider(
        providers: [
          Provider<BookRepository>(create: (_) => bookRepo),
          ChangeNotifierProvider(
            create: (_) => BookDetailProvider(bookRepo),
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
          ChangeNotifierProvider(
            create: (ctx) => OrderProvider(ctx.read<OrderRepository>()),
          ),
          Provider<ReviewRepository>(
            create: (ctx) => ApiReviewRepository(ctx.read<AuthProvider>()),
          ),
        ],
        child: const NestallaApp(),
      ),
    );
  }, (Object error, StackTrace stack) {
    dprint('10. runZonedGuarded error handler: $error');
    dprint('   StackTrace: $stack');
  });
}

class NestallaApp extends StatefulWidget {
  const NestallaApp({super.key});

  @override
  State<NestallaApp> createState() => _NestallaAppState();
}

class _NestallaAppState extends State<NestallaApp> {
  late GoRouter _router;

  @override
  void initState() {
    super.initState();
    dprint('11. NestallaApp.initState()');
    final auth = context.read<AuthProvider>();
    _router = createAppRouter(auth);
    dprint('12. createAppRouter(AuthProvider) dibuat');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Nestalla',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }
}
