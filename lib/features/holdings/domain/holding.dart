import 'package:decimal/decimal.dart';

class Holding {
  final String stockId;
  final int quantity;
  final Decimal averageCost;

  const Holding({
    required this.stockId,
    required this.quantity,
    required this.averageCost,
  });

  Decimal getInvestedValue() {
    return Decimal.fromInt(quantity) * averageCost;
  }

  Decimal getCurrentValue(Decimal currentLtp) {
    return Decimal.fromInt(quantity) * currentLtp;
  }

  Decimal getPnl(Decimal currentLtp) {
    return getCurrentValue(currentLtp) - getInvestedValue();
  }

  Decimal getPnlPercentage(Decimal currentLtp) {
    final invested = getInvestedValue();
    if (invested == Decimal.zero) return Decimal.zero;
    final pnl = getPnl(currentLtp);
    final ratio = (pnl.toDouble() / invested.toDouble()) * 100;
    return Decimal.parse(ratio.toStringAsFixed(4));
  }

  Holding copyWith({
    String? stockId,
    int? quantity,
    Decimal? averageCost,
  }) {
    return Holding(
      stockId: stockId ?? this.stockId,
      quantity: quantity ?? this.quantity,
      averageCost: averageCost ?? this.averageCost,
    );
  }

  Map<String, dynamic> toJson() => {
        'stockId': stockId,
        'quantity': quantity,
        'averageCost': averageCost.toString(),
      };

  factory Holding.fromJson(Map<String, dynamic> json) => Holding(
        stockId: json['stockId'] as String,
        quantity: json['quantity'] as int,
        averageCost: Decimal.parse(json['averageCost'] as String),
      );
}
