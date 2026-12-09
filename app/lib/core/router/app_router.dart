import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../widgets/main_shell.dart';
import '../../features/auth/login_page.dart';
import '../../features/auth/register_page.dart';
import '../../features/book_detail/book_detail_page.dart';
import '../../features/cart/cart_page.dart';
import '../../features/home/home_page.dart';
import '../../features/catalog/katalog_page.dart';
import '../../features/notification/notification_page.dart';
import '../../features/profile/address_form_page.dart';
import '../../features/profile/address_page.dart';
import '../../features/profile/map_picker_page.dart';
import '../../features/profile/faq_page.dart';
import '../../features/profile/my_account_page.dart';
import '../../features/profile/user_profile_page.dart';
import '../../features/auth/otp_verification_page.dart';
import '../../features/auth/reset_password_page.dart';
import '../../providers/address_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/address.dart';
import '../../features/search/search_page.dart';
import '../../features/wishlist/wishlist_page.dart';
import '../../features/auth/forgot_password_page.dart';
import '../../features/orders/my_order_page.dart';
import '../../features/checkout/checkout_page.dart';
import '../../features/review/review_page.dart';
import '../../features/orders/order_detail_page.dart';
import '../../widgets/splash_page.dart';
import 'redirect_target.dart';

// Pemilik page: ganti PlaceholderPage dengan page asli kalian.

GoRouter createAppRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: auth,
    redirect: (context, state) {
      // Saat auth masih melakukan inisialisasi (cek token, dll), tampilkan splash
      if (auth.isInitializing) {
        if (state.matchedLocation == '/splash') return null;
        return '/splash';
      }

      final loggedIn = auth.isLoggedIn;

      // Route publik yang tidak butuh auth
      final publicRoutes = [
        '/splash',
        '/login',
        '/register',
        '/forgot-password',
        '/otp-verification',
        '/reset-password',
        '/home',
        '/katalog',
        '/search',
        '/notifications',
        '/faq',
      ];

      final isPublic = publicRoutes.any((route) =>
          state.matchedLocation == route ||
          state.matchedLocation.startsWith('$route/'));

      // /book/:id adalah publik (bisa dilihat tanpa login)
      final isBookRoute = state.matchedLocation.startsWith('/book/');

      if (isPublic || isBookRoute) {
        // Sudah login dan coba akses login/register → arahkan ke home
        if (loggedIn &&
            (state.matchedLocation == '/login' ||
                state.matchedLocation == '/register')) {
          return safeFromPath(state.uri.queryParameters['from']) ?? '/home';
        }
        return null;
      }

      // Route lain (cart, orders, wishlist, profile, checkout, dll) butuh auth
      if (!loggedIn) {
        return '/login?from=${Uri.encodeQueryComponent(state.uri.toString())}';
      }

      return null;
    },
    routes: [
      // --- Splash ---
      GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),

      // --- Orang A: auth ---
      GoRoute(path: '/login', builder: (_, s) => LoginPage(from: s.uri.queryParameters['from'])),
      GoRoute(path: '/register', builder: (_, _) => const RegisterPage()),
      GoRoute(
        path: '/forgot-password',
        builder: (_, _) => const ForgotPasswordPage(),
      ),

      // --- Halaman dengan bottom navbar ---
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (_, _) => const HomePage()), // B
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/katalog', builder: (_, _) => const KatalogPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/orders',
                builder: (_, _) => const MyOrderPage(),
              ), // D
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/wishlist',
                builder: (_, _) => const WishlistPage(),
              ), // C
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => const MyAccountPage(),
              ), // A // A
            ],
          ),
        ],
      ),

      // --- Halaman tanpa navbar ---
      GoRoute(path: '/search', builder: (_, _) => const SearchPage()), // B
      GoRoute(
        path: '/notifications',
        builder: (_, _) => const NotificationPage(),
      ), // B
      GoRoute(
        path: '/book/:id',
        builder: (_, s) => BookDetailPage(
          bookId: int.tryParse(s.pathParameters['id'] ?? ''),
        ), // C
      ),
      GoRoute(
        path: '/cart',
        builder: (_, _) => const CartPage(),
      ), // C
      GoRoute(
        path: '/checkout',
        builder: (_, _) => const CheckoutPage(),
      ), // D
      GoRoute(
        path: '/orders/:id',
        builder: (_, s) =>
            OrderDetailPage(orderId: int.tryParse(s.pathParameters['id'] ?? '')), // D
      ),
      GoRoute(
        path: '/orders/:id/review',
        builder: (_, s) =>
            ReviewPage(
              orderId: int.tryParse(s.pathParameters['id'] ?? ''),
              bookId: int.tryParse(s.uri.queryParameters['book'] ?? ''),
            ), // D
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (_, _) => const UserProfilePage(),
      ), // A
      GoRoute(
        path: '/profile/addresses',
        builder: (_, _) => const AddressPage(),
      ), // A
      GoRoute(
        path: '/profile/addresses/form',
        builder: (context, s) {
          final editId = s.uri.queryParameters['edit'];
          Address? address;
          if (editId != null) {
            address = context.read<AddressProvider>().getAddressById(int.tryParse(editId) ?? 0);
          }
          return AddressFormPage(address: address);
        },
      ), // A
      GoRoute(
        path: '/profile/map-picker',
        builder: (_, _) => const MapPickerPage(),
      ), // A
      GoRoute(
        path: '/faq',
        builder: (_, _) => const FaqPage(),
      ), // A
      GoRoute(
        path: '/otp-verification',
        builder: (_, _) => const OtpVerificationPage(),
      ), // A
      GoRoute(
        path: '/reset-password',
        builder: (_, _) => const ResetPasswordPage(),
      ), // A
    ],
  );
}
