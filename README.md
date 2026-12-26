# SafeShip Escrow

SafeShip is a Flutter app for people who buy and sell through social media. Sellers can verify that payment is held before shipping. Buyers can inspect the item before releasing payment.

**All payments are simulated.** SafeShip uses Chapa in test mode. No real money changes hands.

## How it works

1. The seller enters the item description, condition, and price. The buyer accepts the terms.
2. The buyer makes a test payment. Once the app confirms payment is held, the seller ships the item and uploads a photo of the shipping receipt.
3. The buyer confirms delivery, then has 24 hours to inspect the item, release payment, or report a problem.

If the timer expires, payment stays on hold until the buyer acts. If the buyer reports a problem, both parties must confirm whether to release or refund the payment.

## Run locally

The app is under development. The `main` branch currently opens Flutter’s starter screen.

From the project root, use Flutter with Dart `^3.14.3` and run:

```sh
flutter pub get
flutter run
```
