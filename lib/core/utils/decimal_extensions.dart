import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

extension DecimalFormatting on Decimal {
  /// Formats Decimal as INR currency (e.g., ₹2,450.00)
  String toCurrency({bool showSymbol = true, int decimalPlaces = 2}) {
    final doubleValue = toDouble();
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: showSymbol ? '₹' : '',
      decimalDigits: decimalPlaces,
    );
    return formatter.format(doubleValue);
  }

  /// Formats Decimal change with sign (e.g., +₹15.50 or -₹8.20)
  String toSignedCurrency({int decimalPlaces = 2}) {
    final isNegative = this < Decimal.zero;
    final absVal = abs().toCurrency(showSymbol: true, decimalPlaces: decimalPlaces);
    if (isNegative) {
      return '-$absVal';
    } else if (this > Decimal.zero) {
      return '+$absVal';
    }
    return absVal;
  }

  /// Formats Decimal percentage (e.g., +1.25% or -0.65%)
  String toSignedPercentage({int decimalPlaces = 2}) {
    final doubleValue = toDouble();
    final sign = doubleValue > 0 ? '+' : '';
    return '$sign${doubleValue.toStringAsFixed(decimalPlaces)}%';
  }
}

class FinancialUtils {
  FinancialUtils._();

  static Decimal parseDecimal(dynamic value) {
    if (value is Decimal) return value;
    if (value is int) return Decimal.fromInt(value);
    if (value is double) return Decimal.parse(value.toString());
    if (value is String) return Decimal.parse(value);
    return Decimal.zero;
  }
}
