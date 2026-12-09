import 'package:decimal/decimal.dart';
import '../domain/stock.dart';

class StockMasterRepository {
  static final List<Stock> _initialStocks = [
    Stock(
      id: 'RELIANCE',
      symbol: 'RELIANCE',
      companyName: 'Reliance Industries Ltd.',
      initialPrice: Decimal.parse('2450.00'),
      previousClose: Decimal.parse('2440.00'),
      currentLtp: Decimal.parse('2450.00'),
    ),
    Stock(
      id: 'TCS',
      symbol: 'TCS',
      companyName: 'Tata Consultancy Services Ltd.',
      initialPrice: Decimal.parse('3850.00'),
      previousClose: Decimal.parse('3820.00'),
      currentLtp: Decimal.parse('3850.00'),
    ),
    Stock(
      id: 'INFY',
      symbol: 'INFY',
      companyName: 'Infosys Ltd.',
      initialPrice: Decimal.parse('1520.00'),
      previousClose: Decimal.parse('1535.00'),
      currentLtp: Decimal.parse('1520.00'),
    ),
    Stock(
      id: 'HDFCBANK',
      symbol: 'HDFCBANK',
      companyName: 'HDFC Bank Ltd.',
      initialPrice: Decimal.parse('1680.00'),
      previousClose: Decimal.parse('1675.00'),
      currentLtp: Decimal.parse('1680.00'),
    ),
    Stock(
      id: 'ICICIBANK',
      symbol: 'ICICIBANK',
      companyName: 'ICICI Bank Ltd.',
      initialPrice: Decimal.parse('1050.00'),
      previousClose: Decimal.parse('1042.00'),
      currentLtp: Decimal.parse('1050.00'),
    ),
    Stock(
      id: 'SBIN',
      symbol: 'SBIN',
      companyName: 'State Bank of India',
      initialPrice: Decimal.parse('775.00'),
      previousClose: Decimal.parse('770.00'),
      currentLtp: Decimal.parse('775.00'),
    ),
    Stock(
      id: 'ITC',
      symbol: 'ITC',
      companyName: 'ITC Ltd.',
      initialPrice: Decimal.parse('460.00'),
      previousClose: Decimal.parse('462.50'),
      currentLtp: Decimal.parse('460.00'),
    ),
    Stock(
      id: 'LT',
      symbol: 'LT',
      companyName: 'Larsen & Toubro Ltd.',
      initialPrice: Decimal.parse('3540.00'),
      previousClose: Decimal.parse('3515.00'),
      currentLtp: Decimal.parse('3540.00'),
    ),
    Stock(
      id: 'BHARTIARTL',
      symbol: 'BHARTIARTL',
      companyName: 'Bharti Airtel Ltd.',
      initialPrice: Decimal.parse('1210.00'),
      previousClose: Decimal.parse('1200.00'),
      currentLtp: Decimal.parse('1210.00'),
    ),
    Stock(
      id: 'AXISBANK',
      symbol: 'AXISBANK',
      companyName: 'Axis Bank Ltd.',
      initialPrice: Decimal.parse('1120.00'),
      previousClose: Decimal.parse('1128.00'),
      currentLtp: Decimal.parse('1120.00'),
    ),
  ];

  List<Stock> getAllStocks() {
    return List.unmodifiable(_initialStocks);
  }

  Stock? getStockById(String id) {
    try {
      return _initialStocks.firstWhere((stock) => stock.id == id);
    } catch (_) {
      return null;
    }
  }
}
