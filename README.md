# SafeShip Escrow

SafeShip is a Flutter app for people who buy and sell through social media. Sellers can verify that payment is held before shipping. Buyers can inspect the item before releasing payment.

**All payments are simulated.** SafeShip uses Chapa in test mode. No real money changes hands.

## How it works

1. The seller enters the item description, condition, and price. The buyer accepts the terms.
2. The buyer makes a test payment. Once the app confirms payment is held, the seller ships the item and uploads a photo of the shipping receipt.
3. The buyer confirms delivery, then has 24 hours to inspect the item, release payment, or report a problem.

If the timer expires, payment stays on hold until the buyer acts. If the buyer reports a problem, both parties must confirm whether to release or refund the payment.

## AI usage

We used AI tools as an assistant while building this project. They helped with:

- explaining Flutter and Django errors when we got stuck
- reviewing code and suggesting small improvements

The work itself was ours: the wireframes in `design/`, the escrow flow,
the screen list, the database models and the PRs were written and reviewed
by the team. Every AI suggestion was read, tested by us and often changed or
rejected before it went in. No code was merged that a team member could not
explain.

We do not use AI to generate the project structure or to write the code for
an issue without understanding it.

## Run locally

The app is under development. Issues are tracked in this repo, one per screen or feature.

From the project root, use Flutter with Dart `^3.14.3` and run:

```sh
flutter pub get
flutter run
```
