# Decisions (F14)

One line each: decision — owner — rejected alternative.

1. One `ApiClient` is the only class that talks HTTP — Ert15 — alternative: every repository calls `http` itself (the token and error mapping would be copied everywhere).
2. All network errors are one `sealed class ApiException` — Ert15 — alternative: a plain `Exception` with a message string (screens could not choose a message by type).
3. `messageFor` is a `switch` without `default` — Ert15 — alternative: a `default` branch (a new error would be silently shown as a generic text).
4. Repositories are interfaces with `Http...` and `Fake...` implementations — Ert15 — alternative: mock the HTTP client in every screen test (slower, more fragile).
5. `main.dart` is the only place that chooses fakes or real — Ert15 — alternative: `if (kDebugMode)` checks inside repositories.
6. State management is `ChangeNotifier` + `provider` — Ert15 — alternative: Bloc (what the original project used; the course requires provider).
7. `SafeNotifier` ignores `notifyListeners` after `dispose` — Ert15 — alternative: cancelling requests (the `http` package cannot cancel them).
8. The catalogue search is sent to the API with a 400 ms debounce — Ert15 — alternative: filter the full list in memory (breaks when the catalogue grows; F4).
9. `_lastRequest` counter drops stale search answers — Ert15 — alternative: apply every answer in arrival order (an old answer could replace a newer one).
10. The token lives only in `flutter_secure_storage` — Ert15 — alternative: `shared_preferences` (plain text on the phone).
11. A 401 on the visits API clears the token and goes to login through `onUnauthorized` — Ert15 — alternative: show an error and let the user find the logout button (F3).
12. Settings are read before `runApp` — Ert15 — alternative: read them in `initState` (the wrong theme flashes for one frame).
13. The join of restaurant + visits is a model (`RestaurantWithVisits`), not widget code — Ert15 — alternative: loops in `build` (cannot be unit-tested).
14. The catalogue is cached in a file with the save time; visits are not cached — Ert15 — alternative: cache both (a stale "delete" or "edit" would confuse the user).
15. The map uses `flutter_map` with OpenStreetMap tiles and a `Geocoder` interface (platform geocoding, fake in tests) — Ert15 — alternative: Google Maps (needs an API key that must not be committed, and a Google account project).
