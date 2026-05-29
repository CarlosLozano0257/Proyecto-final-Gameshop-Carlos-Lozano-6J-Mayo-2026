import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gameshop/core/constants/app_routes.dart';
import 'package:gameshop/presentation/screens/splash/splash_screen.dart';
import 'package:gameshop/presentation/screens/auth/login_screen.dart';
import 'package:gameshop/presentation/screens/auth/register_screen.dart';
import 'package:gameshop/presentation/screens/main_wrapper.dart';
import 'package:gameshop/presentation/screens/admin/admin_home_screen.dart';
import 'package:gameshop/presentation/screens/home/product_details_screen.dart';
import 'package:gameshop/presentation/screens/cart/cart_screen.dart';
import 'package:gameshop/presentation/screens/orders/orders_screen.dart';
import 'package:gameshop/presentation/screens/admin/admin_users_screen.dart';
import 'package:gameshop/presentation/screens/admin/admin_user_details_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash', // <-- Cambiamos el inicio para que sea el Splash
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen()),
    GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen()),
    GoRoute(
        path: AppRoutes.home, builder: (context, state) => const MainWrapper()),
    GoRoute(
        path: '/admin', builder: (context, state) => const AdminHomeScreen()),
    GoRoute(
        path: '/admin/users',
        builder: (context, state) => const AdminUsersScreen()),
    GoRoute(
      path: '/admin/user-details',
      builder: (context, state) {
        final userDoc = state.extra as QueryDocumentSnapshot;
        return AdminUserDetailsScreen(userDoc: userDoc);
      },
    ),
    GoRoute(path: '/cart', builder: (context, state) => const CartScreen()),
    GoRoute(path: '/orders', builder: (context, state) => const OrdersScreen()),
    GoRoute(
      path: '/details',
      builder: (context, state) {
        final game = state.extra as QueryDocumentSnapshot;
        return ProductDetailsScreen(game: game);
      },
    ),
  ],
);
