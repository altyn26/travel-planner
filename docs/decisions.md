# Decisions

All decisions by Altyngul Baisultanova (individual project).

| # | Decision | Rejected alternative | Why |
|---|---|---|---|
| 1 | REST Countries v5 for the catalogue | Open Library, TheMealDB | nested objects, real paging (`limit`/`offset`), fits a travel app |
| 2 | API key in gitignored `env/local.json`, read through `Env` | key in the code | a key in the repository is public; `--dart-define-from-file` keeps it out |
| 3 | MockAPI.io for trips | local Mockoon | same https URL from emulator and phone, no laptop server |
| 4 | dummyjson.com for login | fake login only | real JWT and a real 401 from `/auth/me` |
| 5 | `sealed class ApiException` with 6 subclasses | catching `Exception` and showing `toString()` | the switch in `errorMessage()` is exhaustive: a new error does not compile until handled |
| 6 | `ApiClient.sendToken` flag | checking the host name inside the client | only the auth API needs the user token; 401 without a token means a wrong API key, not a lost session |
| 7 | Infinite scroll with the API's own `offset` | fetching all 250 countries and filtering | less data, the API does the paging (F4) |
| 8 | Search on Done / arrow button | search on every keystroke | fewer requests against a key with a monthly limit |
| 9 | Countries cache as a JSON file in the documents directory | shared_preferences | a list of objects is data, not a setting; temporary directory can be wiped |
| 10 | Token in flutter_secure_storage | shared_preferences | prefs is a plain file on the phone |
| 11 | `TripWithCountry` joins a trip with its country in a model | joining inside `build()` | logic is testable without widgets (F5) |
| 12 | One `AsyncStateView` for loading / error / empty / data | each screen draws its own states | the four states look and behave the same everywhere |
| 13 | `provider` + `ChangeNotifier` per feature | setState in screens | state survives tab switches and is tested without UI |
| 14 | Fake repositories for every feature, chosen in `main.dart` | mocking http in the app | the whole app runs offline with `USE_FAKES=true` |
