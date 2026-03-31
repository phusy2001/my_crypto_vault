import 'package:flutter/material.dart';

import '../pages/auth/change_pin_page.dart';
import '../pages/auth/setup_pin_page.dart';
import '../pages/auth/unlock_pin_page.dart';
import '../pages/dashboard/dashboard_page.dart';
import '../pages/send/send_page.dart';
import '../pages/receive/receive_page.dart';
import '../pages/coin_detail/coin_detail_page.dart';
import '../pages/settings/settings_page.dart';
import '../pages/splash/splash_page.dart';
import '../pages/transaction/transaction_history_page.dart';

/// Global route observer used to notify pages when they are returned to.
final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();

class AppRoutes {
  static const splash = '/';
  static const dashboard = '/dashboard';
  static const setupPin = '/setup-pin';
  static const unlockPin = '/unlock-pin';
  static const send = '/send';
  static const receive = '/receive';
  static const coinDetail = '/coin-detail';
  static const settings = '/settings';
  static const changePin = '/change-pin';
  static const transactionHistory = '/transaction-history';
}

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashPage());
      case AppRoutes.dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardPage());
      case AppRoutes.send:
        return MaterialPageRoute(builder: (_) => const SendPage());
      case AppRoutes.receive:
        return MaterialPageRoute(builder: (_) => const ReceivePage());
      case AppRoutes.coinDetail:
        final coinId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => CoinDetailPage(coinId: coinId),
        );
      case AppRoutes.settings:
        return MaterialPageRoute(builder: (_) => const SettingsPage());
      case AppRoutes.setupPin:
        final args = settings.arguments as SetupPinArgs;
        return MaterialPageRoute(builder: (_) => SetupPinPage(args: args));
      case AppRoutes.unlockPin:
        final autoTrigger = settings.arguments as bool? ?? false;
        return MaterialPageRoute(
          builder: (_) => UnlockPinPage(autoTriggerBiometric: autoTrigger),
        );
      case AppRoutes.changePin:
        return MaterialPageRoute(builder: (_) => const ChangePinPage());
      case AppRoutes.transactionHistory:
        return MaterialPageRoute(
          builder: (_) => const TransactionHistoryPage(),
        );
      default:
        return MaterialPageRoute(
          builder:
              (_) => Scaffold(
                body: Center(child: Text('Route not found: ${settings.name}')),
              ),
        );
    }
  }
}
