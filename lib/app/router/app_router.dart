import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/holdings/presentation/screens/holdings_screen.dart';
import '../../features/market/presentation/screens/market_screen.dart';
import '../../features/orders/domain/order_entity.dart';
import '../../features/orders/presentation/screens/orders_screen.dart';
import '../../features/trading/presentation/screens/order_confirmation_screen.dart';
import '../../features/trading/presentation/screens/trading_ticket_screen.dart';
import '../../features/watchlist/presentation/screens/watchlist_screen.dart';
import 'main_shell_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/watchlist',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainShellScreen(navigationShell: navigationShell);
      },
      branches: [
        // Tab 1: Watchlist
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/watchlist',
              builder: (context, state) => const WatchlistScreen(),
            ),
          ],
        ),
        // Tab 2: Market Overview
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/market',
              builder: (context, state) => const MarketScreen(),
            ),
          ],
        ),
        // Tab 3: Orders & Wallet
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/orders',
              builder: (context, state) => const OrdersScreen(),
            ),
          ],
        ),
        // Tab 4: Portfolio Holdings
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/holdings',
              builder: (context, state) => const HoldingsScreen(),
            ),
          ],
        ),
      ],
    ),

    // Trading Ticket Direct Route
    GoRoute(
      path: '/trade',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final stockId = state.uri.queryParameters['stockId'] ?? 'RELIANCE';
        return TradingTicketScreen(stockId: stockId);
      },
    ),

    // Order Confirmation Direct Route
    GoRoute(
      path: '/order-confirmation',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final order = state.extra as OrderEntity;
        return OrderConfirmationScreen(order: order);
      },
    ),
  ],
);
