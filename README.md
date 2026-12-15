# Travel Planner

A student planning trips abroad finds a country, sees its key facts, and keeps a list of their own trips with dates, budget and status.

Flutter final project (Lab 2 + Final Project), KBTU — Altyngul Baisultanova.

## Screenshots

| Explore | Country details | My trips | Trip form |
|---|---|---|---|
| ![Explore](docs/screenshots/explore.png) | ![Details](docs/screenshots/details.png) | ![Trips](docs/screenshots/trips.png) | ![Form](docs/screenshots/form.png) |

Demo video (2 min, main scenario): [demo-1.1.0.mp4](https://github.com/altyn26/travel-planner/releases/download/v1.1.0/demo-1.1.0.mp4)

## Run

The countries API needs a free key. Copy `env/example.json` to `env/local.json` (gitignored) and put your key there.

```bash
# real APIs
flutter run --dart-define-from-file=env/local.json

# no network at all: every repository is a fake (exam machine)
flutter run --dart-define=USE_FAKES=true

# tests and checks
flutter test
flutter analyze
dart format .
sh tool/check_layers.sh   # empty output = layers are clean
```

Demo login: `emilys` / `emilyspass`.

## Build a release

```bash
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=build/symbols --dart-define-from-file=env/local.json
```

## Architecture in five lines

1. `lib/core/` — `ApiClient` (http, timeout, status → sealed `ApiException`), secure storage, file cache, shared widgets.
2. `lib/features/<name>/` — model, repository interface with `Http…` and `Fake…` implementations, `ChangeNotifier`, screens.
3. Screens `watch` a notifier; the notifier calls a repository; only `ApiClient` knows about HTTP.
4. `main.dart` is the only place that chooses `Http…` or `Fake…` (`USE_FAKES`).
5. Every list has four states (loading, error with Retry, empty with an action, data) through `AsyncStateView`.

## APIs

| Data | API |
|---|---|
| Countries (catalogue, read-only) | [REST Countries v5](https://restcountries.com/docs/countries) — key in `env/local.json` |
| Trips (collection, CRUD) | MockAPI.io — `https://6b12dde9346a7b14ea7575d0.mockapi.io/api/v1/trips` |
| Login | [dummyjson.com](https://dummyjson.com/docs/auth) — `/auth/login`, `/auth/me` |

Postman screenshots: [`docs/postman/`](docs/postman/).

## Tests

56 tests, all green, offline: models (`fromJson` valid and wrong type), `ApiClient` status mapping with `MockClient`, notifiers, pagination, the trip–country join, widget tests for both lists (error + Retry) and the auth gate.

## Team

| Area | Owner |
|---|---|
| Everything (individual project) | Altyngul Baisultanova |

## Decisions

See [docs/decisions.md](docs/decisions.md).
