import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/usecases/wallet/create_wallet_usecase.dart';
import '../../../domain/usecases/wallet/get_wallet_usecase.dart';
import '../../../domain/usecases/wallet/import_wallet_usecase.dart';
import '../../../domain/repositories/wallet_repository.dart';
import 'wallet_event.dart';
import 'wallet_state.dart';

/// Manages wallet lifecycle: load, create, import, delete.
///
/// SECURITY NOTE: This bloc never holds or emits private keys.
/// It only exposes [Wallet] metadata (address, chain, name).
class WalletBloc extends Bloc<WalletEvent, WalletState> {
  final CreateWalletUseCase _createWallet;
  final ImportWalletUseCase _importWallet;
  final GetWalletUseCase _getWallet;
  final WalletRepository _walletRepository;

  WalletBloc({
    required CreateWalletUseCase createWallet,
    required ImportWalletUseCase importWallet,
    required GetWalletUseCase getWallet,
    required WalletRepository walletRepository,
  }) : _createWallet = createWallet,
       _importWallet = importWallet,
       _getWallet = getWallet,
       _walletRepository = walletRepository,
       super(const WalletInitial()) {
    on<WalletLoadRequested>(_onLoad);
    on<WalletCreateRequested>(_onCreate);
    on<WalletImportFromSeedRequested>(_onImportFromSeed);
    on<WalletImportFromKeyRequested>(_onImportFromKey);
    on<WalletDeleteRequested>(_onDelete);
    on<WalletTokenFavoriteToggled>(_onFavoriteToggled);
  }

  Future<void> _onLoad(
    WalletLoadRequested event,
    Emitter<WalletState> emit,
  ) async {
    emit(const WalletLoading());
    try {
      final wallet = await _getWallet();
      if (wallet == null) {
        emit(const WalletNotFound());
        return;
      }
      final favorites = await _walletRepository.getFavoriteTokenIds();
      final tokens =
          (await _walletRepository.getTokenBalances())
              .map((t) => t.copyWith(isFavorite: favorites.contains(t.id)))
              .toList();
      final totalUsd = tokens.fold<double>(0, (sum, t) => sum + t.balanceUsd);
      emit(
        WalletLoaded(wallet: wallet, tokens: tokens, totalBalanceUsd: totalUsd),
      );
    } catch (e) {
      emit(WalletError(e.toString()));
    }
  }

  Future<void> _onCreate(
    WalletCreateRequested event,
    Emitter<WalletState> emit,
  ) async {
    emit(const WalletLoading());
    try {
      final wallet = await _createWallet(name: event.name);
      final favorites = await _walletRepository.getFavoriteTokenIds();
      final tokens =
          (await _walletRepository.getTokenBalances())
              .map((t) => t.copyWith(isFavorite: favorites.contains(t.id)))
              .toList();
      final totalUsd = tokens.fold<double>(0, (sum, t) => sum + t.balanceUsd);
      emit(
        WalletLoaded(wallet: wallet, tokens: tokens, totalBalanceUsd: totalUsd),
      );
    } catch (e) {
      emit(WalletError(e.toString()));
    }
  }

  Future<void> _onImportFromSeed(
    WalletImportFromSeedRequested event,
    Emitter<WalletState> emit,
  ) async {
    emit(const WalletLoading());
    try {
      final wallet = await _importWallet(
        ImportWalletParams(name: event.name, seedPhrase: event.seedPhrase),
      );
      final tokens = await _walletRepository.getTokenBalances();
      final totalUsd = tokens.fold<double>(0, (sum, t) => sum + t.balanceUsd);
      emit(
        WalletLoaded(wallet: wallet, tokens: tokens, totalBalanceUsd: totalUsd),
      );
    } catch (e) {
      emit(WalletError(e.toString()));
    }
  }

  Future<void> _onImportFromKey(
    WalletImportFromKeyRequested event,
    Emitter<WalletState> emit,
  ) async {
    emit(const WalletLoading());
    try {
      final wallet = await _importWallet(
        ImportWalletParams(name: event.name, privateKey: event.privateKey),
      );
      final tokens = await _walletRepository.getTokenBalances();
      final totalUsd = tokens.fold<double>(0, (sum, t) => sum + t.balanceUsd);
      emit(
        WalletLoaded(wallet: wallet, tokens: tokens, totalBalanceUsd: totalUsd),
      );
    } catch (e) {
      emit(WalletError(e.toString()));
    }
  }

  Future<void> _onDelete(
    WalletDeleteRequested event,
    Emitter<WalletState> emit,
  ) async {
    emit(const WalletLoading());
    try {
      await _walletRepository.deleteWallet();
      emit(const WalletNotFound());
    } catch (e) {
      emit(WalletError(e.toString()));
    }
  }

  void _onFavoriteToggled(
    WalletTokenFavoriteToggled event,
    Emitter<WalletState> emit,
  ) async {
    final current = state;
    if (current is! WalletLoaded) return;
    final updated =
        current.tokens.map((t) {
          return t.id == event.tokenId
              ? t.copyWith(isFavorite: !t.isFavorite)
              : t;
        }).toList();
    // Persist the new set of favorites.
    final favoriteIds =
        updated.where((t) => t.isFavorite).map((t) => t.id).toSet();
    await _walletRepository.saveFavoriteTokenIds(favoriteIds);
    emit(
      WalletLoaded(
        wallet: current.wallet,
        tokens: updated,
        totalBalanceUsd: current.totalBalanceUsd,
      ),
    );
  }
}
