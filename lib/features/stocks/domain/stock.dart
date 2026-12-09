import 'package:decimal/decimal.dart';

enum PriceDirection { up, down, unchanged }

class Stock {
  final String id;
  final String symbol;
  final String companyName;
  final Decimal initialPrice;
  final Decimal previousClose;
  final Decimal currentLtp;
  final PriceDirection lastDirection;

  const Stock({
    required this.id,
    required this.symbol,
    required this.companyName,
    required this.initialPrice,
    required this.previousClose,
    required this.currentLtp,
    this.lastDirection = PriceDirection.unchanged,
  });

  Decimal get priceChange => currentLtp - previousClose;

  Decimal get percentageChange {
    if (previousClose == Decimal.zero) return Decimal.zero;
    final changeRatio = (priceChange.toDouble() / previousClose.toDouble()) * 100;
    return Decimal.parse(changeRatio.toStringAsFixed(4));
  }

  Stock copyWith({
    String? id,
    String? symbol,
    String? companyName,
    Decimal? initialPrice,
    Decimal? previousClose,
    Decimal? currentLtp,
    PriceDirection? lastDirection,
  }) {
    return Stock(
      id: id ?? this.id,
      symbol: symbol ?? this.symbol,
      companyName: companyName ?? this.companyName,
      initialPrice: initialPrice ?? this.initialPrice,
      previousClose: previousClose ?? this.previousClose,
      currentLtp: currentLtp ?? this.currentLtp,
      lastDirection: lastDirection ?? this.lastDirection,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'symbol': symbol,
        'companyName': companyName,
        'initialPrice': initialPrice.toString(),
        'previousClose': previousClose.toString(),
        'currentLtp': currentLtp.toString(),
        'lastDirection': lastDirection.name,
      };

  factory Stock.fromJson(Map<String, dynamic> json) => Stock(
        id: json['id'] as String,
        symbol: json['symbol'] as String,
        companyName: json['companyName'] as String,
        initialPrice: Decimal.parse(json['initialPrice'] as String),
        previousClose: Decimal.parse(json['previousClose'] as String),
        currentLtp: Decimal.parse(json['currentLtp'] as String),
        lastDirection: PriceDirection.values.firstWhere(
          (e) => e.name == json['lastDirection'],
          orElse: () => PriceDirection.unchanged,
        ),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Stock &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          currentLtp == other.currentLtp &&
          lastDirection == other.lastDirection;

  @override
  int get hashCode => id.hashCode ^ currentLtp.hashCode ^ lastDirection.hashCode;
}
