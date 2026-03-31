import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/di/injection.dart';
import '../core/security/app_lock_service.dart';
import '../domain/usecases/wallet/create_wallet_usecase.dart';
import '../domain/usecases/wallet/get_wallet_usecase.dart';
import '../domain/usecases/wallet/import_wallet_usecase.dart';
import '../domain/usecases/market/get_market_prices_usecase.dart';
import '../domain/usecases/transaction/get_transaction_history_usecase.dart';
import '../domain/usecases/transaction/send_transaction_usecase.dart';
import '../domain/repositories/wallet_repository.dart';
import '../domain/repositories/market_repository.dart';
import '../domain/repositories/transaction_repository.dart';
import '../core/security/biometric_service.dart';
import '../core/security/key_manager.dart';
import 'blocs/auth/auth_bloc.dart';
import 'blocs/wallet/wallet_bloc.dart';
import 'blocs/market/market_bloc.dart';
import 'blocs/transaction/transaction_bloc.dart';
import 'blocs/theme/theme_cubit.dart';
import 'pages/splash/splash_page.dart';
import 'theme/app_theme.dart';
import 'router/app_router.dart' show AppRouter, AppRoutes, routeObserver;

class MyCryptoVaultApp extends StatefulWidget {
  const MyCryptoVaultApp({super.key});

  @override
  State<MyCryptoVaultApp> createState() => _MyCryptoVaultAppState();
}

class _MyCryptoVaultAppState extends State<MyCryptoVaultApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final StreamSubscription<bool> _lockSub;

  @override
  void initState() {
    super.initState();
    _lockSub = getIt<AppLockService>().lockStream.listen((locked) {
      if (locked) {
        // Push the unlock screen on top of whatever is currently showing.
        // UnlockPinPage handles navigation back to the dashboard on success.
        _navigatorKey.currentState?.pushNamedAndRemoveUntil(
          AppRoutes.unlockPin,
          (route) => false,
          arguments: true, // autoTriggerBiometric = true (auto-lock path)
        );
      }
    });
  }

  @override
  void dispose() {
    _lockSub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create:
              (_) => AuthBloc(
                biometricService: getIt<BiometricService>(),
                appLockService: getIt<AppLockService>(),
                keyManager: getIt<KeyManager>(),
              ),
          // Do NOT fire AuthCheckRequested here — SplashPage drives the flow
        ),
        BlocProvider(
          create:
              (_) => WalletBloc(
                createWallet: getIt<CreateWalletUseCase>(),
                importWallet: getIt<ImportWalletUseCase>(),
                getWallet: getIt<GetWalletUseCase>(),
                walletRepository: getIt<WalletRepository>(),
              ),
        ),
        BlocProvider(
          // Do NOT fire MarketLoadRequested here — DashboardPage triggers it
          // when the user actually reaches the screen, avoiding a wasted API
          // call during startup while the app is still on the splash screen.
          create:
              (_) => MarketBloc(
                getMarketPrices: getIt<GetMarketPricesUseCase>(),
                marketRepository: getIt<MarketRepository>(),
              ),
        ),
        BlocProvider(
          create:
              (_) => TransactionBloc(
                getHistory: getIt<GetTransactionHistoryUseCase>(),
                sendTransaction: getIt<SendTransactionUseCase>(),
                transactionRepository: getIt<TransactionRepository>(),
              ),
        ),
        BlocProvider(create: (_) => ThemeCubit()..loadSaved()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder:
            (context, themeMode) => Listener(
              // Reset the inactivity timer on every pointer-down event so the
              // auto-lock countdown only runs while the user is idle.
              onPointerDown: (_) => getIt<AppLockService>().onUserActivity(),
              child: MaterialApp(
                title: 'MyCryptoVault',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: themeMode,
                navigatorKey: _navigatorKey,
                onGenerateRoute: AppRouter.onGenerateRoute,
                navigatorObservers: [routeObserver],
                // SplashPage owns all startup navigation decisions.
                // Never swap home via BlocBuilder — that conflicts with Navigator.push*.
                home: const SplashPage(),
              ),
            ),
      ),
    );
  }
}
