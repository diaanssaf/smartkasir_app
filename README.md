# SmartKasir App

Flutter point-of-sale application for Mobile Programming practicum modules 10-14.
The Week 14 module integrates the existing product, cashier, and customer
features with transaction entry and sales reporting.

## Week 14 features

- Dynamic shopping cart with stock-limit validation.
- SQLite v4 master/detail transaction tables.
- Atomic transaction saving with automatic product-stock deduction.
- Cashier checkout with payment and change calculation.
- Daily sales summary and transaction history with receipt details.
- Four-tab navigation for dashboard, POS, history, and store settings.

## Run

1. Install Flutter and select Chrome as the target device.
2. From the project directory, run `flutter pub get`.
3. Run the app with `flutter run -d chrome`.

## Verify

Run `flutter analyze` and `flutter test` from the project directory.
