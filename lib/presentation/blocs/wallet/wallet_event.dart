import 'package:equatable/equatable.dart';

abstract class WalletEvent extends Equatable {
  const WalletEvent();
  @override
  List<Object?> get props => [];
}

class WalletLoadRequested extends WalletEvent {
  const WalletLoadRequested();
}

class WalletCreateRequested extends WalletEvent {
  final String name;
  const WalletCreateRequested({required this.name});
  @override
  List<Object?> get props => [name];
}

class WalletImportFromSeedRequested extends WalletEvent {
  final String seedPhrase;
  final String name;
  const WalletImportFromSeedRequested({
    required this.seedPhrase,
    required this.name,
  });
  @override
  List<Object?> get props => [seedPhrase, name];
}

class WalletImportFromKeyRequested extends WalletEvent {
  final String privateKey;
  final String name;
  const WalletImportFromKeyRequested({
    required this.privateKey,
    required this.name,
  });
  @override
  List<Object?> get props => [name];
}

class WalletDeleteRequested extends WalletEvent {
  const WalletDeleteRequested();
}

class WalletTokenFavoriteToggled extends WalletEvent {
  final String tokenId;
  const WalletTokenFavoriteToggled(this.tokenId);
  @override
  List<Object?> get props => [tokenId];
}
