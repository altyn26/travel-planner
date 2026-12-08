# Travel Planner — Proposal

## The user and the sentence

A student planning trips abroad finds a country, sees its key facts, and keeps a list of their own trips with dates, budget and status.

## Features (lib/features/)

| Feature | What it does | Owner |
|---|---|---|
| catalogue | search countries (REST Countries v5), infinite scroll, details, offline file cache | Altyngul Baisultanova |
| trips | my trips: create / read / update / delete on MockAPI, joined with country data | Altyngul Baisultanova |
| auth | login with JWT (dummyjson.com), session restore, sign out, 401 → login | Altyngul Baisultanova |
| dashboard, settings, about | statistics, dark mode, profile photo, version and environment | Altyngul Baisultanova |

## Screens

1. Login — validation, disabled button in flight, error under the form
2. Explore — search, infinite scroll, 4 states, offline banner, grid at ≥ 600 px
3. Country details — nested names, flag, capital, currency, map link, "Plan a trip"
4. My trips — 4 states, edit, delete with confirmation, pull to refresh
5. Trip form — create/edit, date pickers, dropdowns, validators, PopScope
6. Dashboard — totals, budget, trips by status (trips joined with countries)
7. Profile & settings — name, photo with camera permission, dark mode, sign out
8. About — version, environment, data mode, API hosts

## Data

- Catalogue: REST Countries v5. `Country(code, names{common, official}, flag{url_png, emoji}, region, population, subregion?, capital?, area?, currency{code, name, symbol?}?, mapsUrl?)`; page wrapper `data.objects` + `data.meta{total, more}`.
- Collection: MockAPI.io `/api/v1/trips`. `Trip(id, countryCode, countryName, startDate, endDate, budget, notes, rating, status)`.
- Auth: dummyjson.com `/auth/login` → `accessToken`, `/auth/me`.

## Storage and device

token → flutter_secure_storage; theme, display name, photo path → shared_preferences; countries cache → JSON file in the documents directory; camera / gallery for the profile photo.

## Split

Individual project: all features, `core/`, tests and release are owned by Altyngul Baisultanova.

## Risks

1. REST Countries moved to v5 and now requires an API key with a monthly limit → key in a gitignored env file, file cache, `USE_FAKES=true` for the demo.
2. MockAPI is down or slow → 10 s timeout, honest error with Retry, the whole app runs on fakes.
