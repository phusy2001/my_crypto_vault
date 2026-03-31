import 'package:get_it/get_it.dart';

import '../network/dio_client.dart';
import '../security/encryption_service.dart';
import '../security/secure_storage_service.dart';
import '../security/key_manager.dart';
import '../security/biometric_service.dart';
import '../security/app_lock_service.dart';
import '../../data/datasources/local/hive_datasource.dart';
import '../../data/datasources/remote/market_remote_datasource.dart';
import '../../data/datasources/remote/binance_websocket_datasource.dart';
import '../../data/repositories/wallet_repository_impl.dart';
import '../../data/repositories/market_repository_impl.dart';
import '../../data/repositories/transaction_repository_impl.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../../domain/repositories/market_repository.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/usecases/wallet/create_wallet_usecase.dart';
import '../../domain/usecases/wallet/import_wallet_usecase.dart';
import '../../domain/usecases/wallet/get_wallet_usecase.dart';
import '../../domain/usecases/market/get_market_prices_usecase.dart';
import '../../domain/usecases/transaction/send_transaction_usecase.dart';
import '../../domain/usecases/transaction/get_transaction_history_usecase.dart';

/// Global service locator instance
final GetIt getIt = GetIt.instance;

/// Register all dependencies. Called once in main().
Future<void> configureDependencies() async {
  // ── Core / Security ──────────────────────────────────────────────────────
  getIt.registerLazySingleton<EncryptionService>(() => EncryptionService());
  getIt.registerLazySingleton<SecureStorageService>(
    () => SecureStorageService(),
  );
  getIt.registerLazySingleton<KeyManager>(
    () => KeyManager(encryptionService: getIt(), secureStorageService: getIt()),
  );
  getIt.registerLazySingleton<BiometricService>(() => BiometricService());
  getIt.registerLazySingleton<AppLockService>(
    () => AppLockService(biometricService: getIt()),
  );

  // ── Network ───────────────────────────────────────────────────────────────
  getIt.registerLazySingleton<DioClient>(() => DioClient());

  // ── Data sources ─────────────────────────────────────────────────────────
  getIt.registerLazySingleton<HiveDatasource>(() => HiveDatasource());
  getIt.registerLazySingleton<MarketRemoteDatasource>(
    () => MarketRemoteDatasource(getIt<DioClient>().dio),
  );
  getIt.registerLazySingleton<BinanceWebSocketDatasource>(
    () => BinanceWebSocketDatasource(),
  );

  // ── Repositories ─────────────────────────────────────────────────────────
  getIt.registerLazySingleton<WalletRepository>(
    () => WalletRepositoryImpl(keyManager: getIt(), hiveDatasource: getIt()),
  );
  getIt.registerLazySingleton<MarketRepository>(
    () =>
        MarketRepositoryImpl(remoteDatasource: getIt(), wsDatasource: getIt()),
  );
  getIt.registerLazySingleton<TransactionRepository>(
    () =>
        TransactionRepositoryImpl(keyManager: getIt(), hiveDatasource: getIt()),
  );

  // ── Use cases ─────────────────────────────────────────────────────────────
  getIt.registerFactory(() => CreateWalletUseCase(getIt()));
  getIt.registerFactory(() => ImportWalletUseCase(getIt()));
  getIt.registerFactory(() => GetWalletUseCase(getIt()));
  getIt.registerFactory(() => GetMarketPricesUseCase(getIt()));
  getIt.registerFactory(() => SendTransactionUseCase(getIt()));
  getIt.registerFactory(() => GetTransactionHistoryUseCase(getIt()));
}
