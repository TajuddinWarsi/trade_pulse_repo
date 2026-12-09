# 021 Trading App – Production-Quality Simulated Stock Trading Application (Trade Pulse)

A production-quality simulated Indian stock trading application built with **Flutter**, **Dart**, **Riverpod**, **GoRouter**, **Hive local storage**, and exact monetary arithmetic using the **decimal** package.

---

## 🌟 Application Overview

Trade Pulse simulates an Indian equity trading platform featuring:
1. **Watchlist Management**: Multiple watchlists, stock creation/renaming/deletion, drag-and-drop reordering, duplicate prevention, and persistent storage.
2. **Live Market Overview**: Continuous mock market tick streaming with green/red price flash animations and a high-frequency stress-test mode (50+ ticks/sec).
3. **Buy/Sell Trading Ticket**: Real-time market order execution with live price updates, quantity validation, projected order value, wallet balance checks, and atomic execution.
4. **Portfolio Holdings**: Live profit & loss tracking (P&L in INR and %), weighted average purchase price calculations, portfolio summary header, dynamic sorting (P&L, Symbol, Market Value), and automatic holding cleanup upon full liquidation.
5. **Wallet & Order History**: Centralized wallet management (starting balance ₹1,00,000.00) with atomic transaction handling and order log persistence across restarts.

---

## 🚀 Key Architectural Highlights

- **Centralized Single-Source-of-Truth Market Feed**: All screens consume prices from one central `MockMarketDataService`. Price updates are emitted via Dart broadcast streams and Riverpod providers.
- **Granular Riverpod Selectors**: Individual list rows subscribe *only* to their respective stock ID (`ref.watch(stockPriceProvider(stockId))`), preventing full list or full screen rebuilds even during 50+ ticks/sec stress mode.
- **Floating-Point Drift Prevention**: Every financial metric (LTP, Wallet Balance, Order Value, Invested Amount, P&L, Weighted Average Cost) uses `Decimal` arithmetic. No raw double floating-point errors.
- **Clean Architecture & MVVM**:
  - `domain`: Pure Dart entities (`Stock`, `Watchlist`, `Holding`, `OrderEntity`), value objects, repository interfaces.
  - `data`: Hive storage adapters, `StockMasterRepository`, `TradingRepository`, `MockMarketDataService`.
  - `presentation`: Riverpod state notifiers, UI screens, reusable price animation widgets.
- **Zero Real Backend Required**: Starts instantly with deterministic master stock data and local Hive persistence using only:
  ```bash
  flutter pub get
  flutter run
  ```

---

## 📱 Technology Stack

| Component | Library / Framework | Version | Purpose |
| :--- | :--- | :--- | :--- |
| **Framework** | Flutter (Stable Channel) | `3.29.1` | Mobile UI framework |
| **Language** | Dart | `3.7.0` | Strongly typed Dart SDK |
| **State Management** | `flutter_riverpod` | `^2.6.1` | Reactive MVVM state management |
| **Navigation** | `go_router` | `^14.8.1` | Declarative routing with `StatefulShellRoute` |
| **Local Persistence** | `hive` & `hive_flutter` | `^2.2.3` | Fast key-value local storage |
| **Financial Calculations** | `decimal` | `^3.2.7` | Arbitrary precision decimal arithmetic |
| **Currency Formatting** | `intl` | `^0.19.0` | INR (`₹`) formatting & date formatting |
| **Unique Identifiers** | `uuid` | `^4.6.0` | Unique Order ID generation |
| **Testing** | `flutter_test` & `mocktail` | - | Automated unit, widget, and integration tests |

---

## 📁 Directory Structure

```text
lib/
├── main.dart
│
├── app/
│   ├── constants/
│   │   └── app_colors.dart
│   ├── router/
│   │   ├── app_router.dart
│   │   └── main_shell_screen.dart
│   └── theme/
│       └── app_theme.dart
│
├── core/
│   ├── storage/
│   │   └── hive_storage_service.dart
│   ├── utils/
│   │   └── decimal_extensions.dart
│   └── widgets/
│       └── price_flash_widget.dart
│
└── features/
    ├── stocks/
    │   ├── data/
    │   │   └── stock_master_repository.dart
    │   └── domain/
    │       └── stock.dart
    │
    ├── market/
    │   ├── data/
    │   │   └── mock_market_data_service.dart
    │   └── presentation/
    │       ├── providers/
    │       │   └── market_providers.dart
    │       └── screens/
    │           └── market_screen.dart
    │
    ├── watchlist/
    │   ├── data/
    │   │   └── watchlist_repository.dart
    │   ├── domain/
    │   │   └── watchlist.dart
    │   └── presentation/
    │       ├── providers/
    │       │   └── watchlist_notifier.dart
    │       ├── widgets/
    │       │   ├── stock_picker_dialog.dart
    │       │   └── watchlist_stock_row.dart
    │       └── screens/
    │           └── watchlist_screen.dart
    │
    ├── trading/
    │   ├── data/
    │   │   └── trading_repository.dart
    │   └── presentation/
    │       ├── providers/
    │       │   └── trading_providers.dart
    │       └── screens/
    │           ├── order_confirmation_screen.dart
    │           └── trading_ticket_screen.dart
    │
    ├── holdings/
    │   ├── domain/
    │   │   └── holding.dart
    │   └── presentation/
    │       └── screens/
    │           └── holdings_screen.dart
    │
    └── orders/
        ├── domain/
        │   └── order_entity.dart
        └── presentation/
            └── screens/
                └── orders_screen.dart
```

---

## 📊 Stock Master Data (Exact 10 Deterministic Indian Equities)

The application starts with exactly 10 deterministic Indian stocks:
1. `RELIANCE` – Reliance Industries Ltd. (₹2,450.00)
2. `TCS` – Tata Consultancy Services Ltd. (₹3,850.00)
3. `INFY` – Infosys Ltd. (₹1,520.00)
4. `HDFCBANK` – HDFC Bank Ltd. (₹1,680.00)
5. `ICICIBANK` – ICICI Bank Ltd. (₹1,050.00)
6. `SBIN` – State Bank of India (₹775.00)
7. `ITC` – ITC Ltd. (₹460.00)
8. `LT` – Larsen & Toubro Ltd. (₹3,540.00)
9. `BHARTIARTL` – Bharti Airtel Ltd. (₹1,210.00)
10. `AXISBANK` – Axis Bank Ltd. (₹1,120.00)

---

## 🧮 Financial Calculation Formulas

### 1. Weighted Average Purchase Cost
When additional shares of an existing stock are bought:
$$\text{New Avg Cost} = \frac{(\text{Existing Qty} \times \text{Existing Avg Cost}) + (\text{New Qty} \times \text{Purchase Price})}{\text{Total Quantity}}$$

### 2. Portfolio Holding P&L
$$\text{Invested Value} = \text{Quantity} \times \text{Average Cost}$$
$$\text{Current Market Value} = \text{Quantity} \times \text{Current LTP}$$
$$\text{P\&L (INR)} = \text{Current Value} - \text{Invested Value}$$
$$\text{P\&L \%} = \left( \frac{\text{P\&L}}{\text{Invested Value}} \right) \times 100$$

### 3. Aggregate Portfolio Summary
$$\text{Total Invested} = \sum \text{Holding Invested Values}$$
$$\text{Total Current Value} = \sum \text{Holding Current Values}$$
$$\text{Total P\&L} = \text{Total Current Value} - \text{Total Invested}$$

---

## ⚙️ Setup and Execution Instructions

### Prerequisites
- Flutter SDK `3.29.1` or compatible stable version.
- Dart SDK `3.7.0` or higher.

### Run Application
1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd trade_pulse
   ```
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   flutter run
   ```

---

## 🧪 Running Automated Tests

Run the complete suite of unit tests, widget tests, and integration tests:

```bash
flutter test
```

### Test Coverage Highlights
- `test/unit/financial_calculations_test.dart`: Currency formatting, weighted average cost calculation, and P&L percentage formulas.
- `test/unit/mock_market_data_service_test.dart`: Master stock data initialization, tick stream emission, and stress test mode toggles.
- `test/unit/watchlist_notifier_test.dart`: Multi-watchlist creation, renaming, deletion, drag-and-drop reordering, and duplicate prevention.
- `test/unit/trading_repository_test.dart`: Atomic Buy & Sell execution, wallet balance deductions, holding quantity reductions, and complete holding cleanup.
- `test/widget/trading_ticket_screen_test.dart`: Quantity input validation, balance check alerts, and buy/sell segment toggling.
- `test/widget/holdings_screen_test.dart`: Portfolio summary card rendering, empty states, and dynamic sorting.
- `test/integration/app_flow_test.dart`: Full end-to-end user lifecycle test covering launch, stock purchase, wallet deduction, holding creation, live P&L updates, partial sell, full sell, and holding cleanup.

---

## ⚡ High-Frequency Stress Test Mode

Trade Pulse includes a dedicated **Stress Test Mode** accessible via the top app bar of the **Market** screen:
- **Normal Mode**: Ticks emit every ~400ms.
- **Stress Test Mode**: Ticks emit every **20ms (50+ ticks/second)**.
- Demonstrates smooth 60 FPS scrolling and zero UI jank due to granular Riverpod price binding (`ref.watch(stockPriceProvider(id))`).

---

## 📽️ Walkthrough Video Placeholder

- **Video Link**: `[Insert Walkthrough Video Link Here]`
