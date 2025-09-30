class PortfolioItem {
  final String coinId;
  final String coinSymbol;
  final String coinName;
  final double quantity;

  const PortfolioItem({
    required this.coinId,
    required this.coinSymbol,
    required this.coinName,
    required this.quantity,
  });

  PortfolioItem copyWith({double? quantity}) => PortfolioItem(
    coinId: coinId,
    coinSymbol: coinSymbol,
    coinName: coinName,
    quantity: quantity ?? this.quantity,
  );

  factory PortfolioItem.fromJson(Map<String, dynamic> json) {
    return PortfolioItem(
      coinId: json['coinId'] as String,
      coinSymbol: json['coinSymbol'] as String,
      coinName: json['coinName'] as String,
      quantity: (json['quantity'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'coinId': coinId,
    'coinSymbol': coinSymbol,
    'coinName': coinName,
    'quantity': quantity,
  };
}


