# SafeShip Escrow — Flutter app

Client app for the SafeShip escrow marketplace (buyer + seller), mobile and web.

## Layout

```
design/        wireframes (source of truth for every screen)
milestones/    one folder per milestone, one markdown file per issue
```

The issues in `milestones/` are also on the repo's Issues tab, grouped into
milestones M1-M4. Pull your track's issues, work them, push on a branch and
open a PR.

## Backend

REST API lives in the [escrow-backend](../escrow-backend) repo (Django + DRF).
Run it on port 8000, dev OTP is printed in the backend log.

## Running the app

```
flutter pub get
flutter run --dart-define=API_BASE=http://localhost:8000
```

Android emulator uses `http://10.0.2.2:8000` by default.
Demo accounts, password `pass1234`:
seller `+251911111111` · buyer `+251922222222`

## Tracks (6 people)

| Track | Area |
|---|---|
| A | Foundation & auth |
| B | Buyer payment |
| C | Buyer delivery & release |
| D | Seller flow |
| E | Shared screens |
| F | QA & release |
