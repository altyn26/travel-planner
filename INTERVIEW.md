# INTERVIEW

Twenty junior Flutter questions, each in three sentences: **definition · where it lives in my code · one level deeper**.
The lecture slides were not available, so this is the standard junior question bank; numbers 10 and 14 match the practice.
Mark with ⭐ the answers that took more than 40 seconds or started with "it depends" when practising in pairs — rehearse those again.

---

## 1. StatelessWidget vs StatefulWidget
A StatelessWidget only turns its constructor fields into UI; a StatefulWidget has a `State` object that keeps changing data between rebuilds.
`CountryDetailsScreen` is stateless — the country comes through the constructor; `TripFormScreen` is stateful because it owns four controllers, the dates and the dirty flag.
The widget itself is still immutable and cheap to recreate — it is the `State` that survives rebuilds, which is why controllers live there and not in the widget.

## 2. What is BuildContext
It is the widget's position in the tree, and through it a widget finds things above it: the theme, the Navigator, providers.
Every `context.watch<TripNotifier>()` and `Navigator.of(context)` in my screens is a lookup upward from that position.
After an `await` the widget may already be gone, so its context is no longer valid — that is why I check `context.mounted` before using it again.

## 3. The State lifecycle
`initState` runs once, `build` runs on every change, `dispose` runs once when the widget leaves the tree.
In `CountriesScreen` I add the scroll listener in `initState` and dispose both controllers in `dispose`.
Without `dispose` a controller keeps its listeners alive after the screen is closed — a memory leak that `flutter analyze` does not catch.

## 4. What does setState do
It marks the State as dirty so Flutter calls `build` again on the next frame.
In `LoginScreen` the eye button calls `setState` to flip `_hidePassword`; in `TripFormScreen` the dropdowns call it to store the chosen status.
I use setState only for local UI state; data shared by several screens lives in a ChangeNotifier, because setState cannot reach another screen.

## 5. Why const constructors
A `const` widget is created once at compile time and reused, so Flutter can skip rebuilding it.
Most of my static pieces are const: `const SizedBox(height: 16)`, `const Icon(Icons.add)`, `const ListTile(...)` on the About screen.
The analyzer rule `prefer_const_constructors` is not about style — it directly reduces work on every rebuild of a long list.

## 6. Keys
A key tells Flutter which old element matches which new widget when a list of the same type changes.
I use `GlobalKey<FormState>` in the login screen and the trip form to call `validate()` on the whole form.
Without keys, removing an item from the middle of a stateful list can make the wrong item keep the old state — `ValueKey(trip.id)` fixes that.

## 7. Future vs Stream, async/await
A Future is one value that arrives later; a Stream is many values over time.
All my network calls return Futures: `await _repository.search(...)` in `CountryNotifier.load()`.
`await` does not block the UI thread — Dart pauses that function and keeps drawing frames, which is why a loading spinner can spin while the request runs.

## 8. FutureBuilder and the future created in build
FutureBuilder rebuilds when a Future completes, but the Future must be created once, not inside `build`.
My About screen uses `FutureBuilder` on `PackageInfo.fromPlatform()`; my lists use a ChangeNotifier instead.
If you write `future: api.load()` inside `build`, every rebuild starts a new request — the screen flickers and the server gets many calls; store the future in a field or in a notifier.

## 9. mounted after await
`mounted` (or `context.mounted`) is true while the widget is still in the tree.
In `TripsScreen._openForm` and `CountryDetailsScreen._planTrip` I return early if `!context.mounted` after every `await` before showing a SnackBar.
The user can leave the screen while a request runs; touching the context of a disposed widget throws, so the check after each await is a habit, not an option.

## 10. watch / read / select
`watch` subscribes the widget and rebuilds it on every `notifyListeners`; `read` just gets the object without subscribing; `select` subscribes to one value only.
In `TripsScreen.build` I `watch<TripNotifier>()`; in the delete callback I `read<TripNotifier>()`.
`read` inside `build` is a bug — the screen never updates; `select` is for small widgets like a count badge: `context.select<TripNotifier, int>((n) => n.totalTrips)` rebuilds only when that number changes.

## 11. ChangeNotifier and why provider
A ChangeNotifier holds state and calls `notifyListeners()` when it changes; provider puts it above the widgets that need it.
I have one notifier per feature — `CountryNotifier`, `TripNotifier`, `AuthNotifier`, `SettingsNotifier` — created in `main.dart` above `MaterialApp`.
The notifier has no BuildContext, so it is tested without any widget: `trip_notifier_test.dart` checks create, update, delete and offline with a fake repository.

## 12. Navigation and returning a result
`Navigator.push` opens a screen and returns a Future; `Navigator.pop(context, value)` completes it with a value.
`TripsScreen` does `await push<Trip>(...)` and the form ends with `Navigator.pop(context, trip)`.
The form never saves to the server itself — it returns the trip and the caller decides create or update, so one form serves both cases.

## 13. Calling a REST API
I build the address with `Uri.https`, send with the `http` package, add a timeout and check the status before reading the body.
All of it lives in `core/api/api_client.dart`: 10 s timeout, status → exception mapping, `utf8.decode(bodyBytes)`.
Only `ApiClient` and `*_repository.dart` import `package:http` — `tool/check_layers.sh` proves it — so swapping the backend never touches a screen.

## 14. JSON: int vs double
JSON has one number type, so `900` and `900.0` are both valid for the same field and Dart may decode either as `int` or `double`.
In `country.dart` and `trip.dart` I read numbers as `num` and convert: `(json['budget'] as num).toDouble()`.
`json['budget'] as double` works in every test with `900.5` and crashes on a real server that sends `900` — a TypeError that the repository turns into `BadResponseException`.

## 15. Error handling with sealed classes
A `sealed class` has a closed set of subclasses known to the compiler, so a `switch` over it must cover all of them.
`ApiException` has six subclasses in `api_exception.dart`; `errorMessage()` in `error_message.dart` switches over them without `default`.
If I add `TooManyRequestsException` for 429, the code stops compiling until every switch handles it — a forgotten error becomes a compile error, not a blank screen.

## 16. Repository pattern and fakes
A repository is an interface for getting data; the screen and the notifier depend on the interface, not on HTTP.
`TripRepository` has `HttpTripRepository` and `FakeTripRepository`; `main.dart` chooses one by `USE_FAKES`.
The fake can fail on demand (`failure = ServerException(503)`), which is how `trips_screen_test.dart` checks the error state and Retry without a network.

## 17. Where to store data
Small settings go to shared_preferences, secrets to flutter_secure_storage, lists of objects to a file.
Theme and photo path are in prefs (`settings_notifier.dart`), the token in `secure_store.dart`, the countries cache in a JSON file in the documents directory (`country_cache.dart`).
Prefs is a plain file anyone can read on a rooted phone, and the temporary directory can be wiped by the system — so a token in prefs or a cache in temp are both bugs.

## 18. Runtime permissions
A permission is requested at the moment the user needs the feature, and every status must be handled.
`photo_service.dart` asks for the camera only when "Take a photo" is tapped; `settings_screen.dart` handles granted, denied and permanentlyDenied.
After "Don't ask again" the system dialog never appears, so `permanentlyDenied` shows my own dialog with a button to `openAppSettings()`.

## 19. Unit vs widget tests
A unit test checks a function or class without UI; a widget test pumps widgets and taps them in a fake environment.
`api_client_test.dart` is unit (MockClient returns 404, 500, a timeout); `trips_screen_test.dart` is widget (503 → Retry → list).
Both run offline in about ten seconds — 56 tests — because everything that touches the network is behind an interface with a fake.

## 20. Debug vs release build, signing
Debug runs in the Dart VM with hot reload and checks; release is compiled ahead of time, smaller and faster, without a debugger.
`android/app/build.gradle.kts` signs release with my own upload key read from the gitignored `key.properties`; About shows `kReleaseMode`.
The key can never be lost — Android installs an update only with the same signature — and `--split-debug-info` keeps the symbols to read an obfuscated stack trace.

---

# Three stories

## A bug in five beats — "Gradle build daemon disappeared"
**Symptom.** `flutter build apk --release` ran for ten minutes and died with "Gradle build daemon disappeared unexpectedly"; debug runs were fine.
**Wrong first guess.** I thought my new signing config in `build.gradle.kts` was broken and started re-checking the keystore and passwords.
**What actually found it.** The message said the process was *killed*, so I looked at the machine: `gradle.properties` asked for 8 GB of heap (`-Xmx8G`) and drive C had 2 GB free — Windows was killing Java.
**The fix.** Heap down to 3 GB, the Gradle cache moved to drive D with `GRADLE_USER_HOME`, emulator closed during the build, only arm64 built; the APK came out signed, 17.7 MB.
**The habit.** Read the error for the *kind* of failure (killed vs compile error) before touching code, and check memory and disk first when a build dies with no stack trace.

## A design decision — the `sendToken` flag
At first `ApiClient` checked the host name inside (`if host == 'dummyjson.com'`) to decide whether to send the user token and how to treat 401.
I replaced it with a constructor flag: only the auth client gets `sendToken: true`; for the others a 401 means a wrong API key, not an expired session.
The alternative — keeping host checks or one client for all APIs — would leak the token to MockAPI and REST Countries and log the user out when the countries key is wrong; the flag costs one parameter and is covered by two tests.

## One thing I would do differently
My first commits went straight to `main` in large chunks, and pull requests started only in the last week, so the history does not show the plan.
Next time I would open a branch and a pull request per feature from the first day — models, then fakes, then screens — with small commits.
The history would then read like the plan, and every change would have a place where I wrote why.
