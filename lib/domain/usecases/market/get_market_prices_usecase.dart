import '../../entities/market_coin.dart';
import '../../repositories/market_repository.dart';

class GetMarketPricesUseCase {
  final MarketRepository _repository;
  const GetMarketPricesUseCase(this._repository);

  Future<List<MarketCoin>> call({int limit = 10}) =>
      _repository.getTopCoins(limit: limit);
}
