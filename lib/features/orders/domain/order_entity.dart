import 'package:decimal/decimal.dart';

enum OrderType { buy, sell }

enum OrderStatus { executed, failed }

class OrderEntity {
  final String orderId;
  final String stockId;
  final String stockSymbol;
  final OrderType type;
  final int quantity;
  final Decimal price;
  final Decimal totalValue;
  final DateTime timestamp;
  final OrderStatus status;
  final String? failureReason;

  const OrderEntity({
    required this.orderId,
    required this.stockId,
    required this.stockSymbol,
    required this.type,
    required this.quantity,
    required this.price,
    required this.totalValue,
    required this.timestamp,
    required this.status,
    this.failureReason,
  });

  Map<String, dynamic> toJson() => {
        'orderId': orderId,
        'stockId': stockId,
        'stockSymbol': stockSymbol,
        'type': type.name,
        'quantity': quantity,
        'price': price.toString(),
        'totalValue': totalValue.toString(),
        'timestamp': timestamp.toIso8601String(),
        'status': status.name,
        'failureReason': failureReason,
      };

  factory OrderEntity.fromJson(Map<String, dynamic> json) => OrderEntity(
        orderId: json['orderId'] as String,
        stockId: json['stockId'] as String,
        stockSymbol: json['stockSymbol'] as String,
        type: OrderType.values.byName(json['type'] as String),
        quantity: json['quantity'] as int,
        price: Decimal.parse(json['price'] as String),
        totalValue: Decimal.parse(json['totalValue'] as String),
        timestamp: DateTime.parse(json['timestamp'] as String),
        status: OrderStatus.values.byName(json['status'] as String),
        failureReason: json['failureReason'] as String?,
      );
}
