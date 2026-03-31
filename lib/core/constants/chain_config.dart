/// Blockchain network configuration.
enum ChainId {
  ethereum(1, 'Ethereum', 'ETH', 18),
  bsc(56, 'BNB Smart Chain', 'BNB', 18),
  polygon(137, 'Polygon', 'MATIC', 18);

  const ChainId(this.id, this.name, this.symbol, this.decimals);

  final int id;
  final String name;
  final String symbol;
  final int decimals;
}

class ChainConfig {
  ChainConfig._();

  static const Map<ChainId, String> rpcUrls = {
    ChainId.ethereum: 'https://mainnet.infura.io/v3/YOUR_PROJECT_ID',
    ChainId.bsc: 'https://bsc-dataseed.binance.org/',
    ChainId.polygon: 'https://polygon-rpc.com/',
  };

  static const Map<ChainId, String> explorerUrls = {
    ChainId.ethereum: 'https://etherscan.io',
    ChainId.bsc: 'https://bscscan.com',
    ChainId.polygon: 'https://polygonscan.com',
  };
}
