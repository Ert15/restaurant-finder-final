# Changelog

## 1.1.0+2 - unreleased
- (exam release: list the changes made during the defence preparation here)

## 1.0.0+1 - unreleased
- Login (dummyjson), token in secure storage, sign out, 401 returns to login.
- Restaurant catalogue with debounced search against the API, file cache and stale banner.
- Restaurant detail with my visits and the join of restaurant + visits (`RestaurantWithVisits`).
- "Мои визиты": create, edit, delete with confirmation (MockAPI.io), offline banner with the last error.
- "Карта" tab: restaurants on an OpenStreetMap map (addresses are geocoded, no API key), tap a pin for a card with a link to the detail screen.
- Settings: dark mode, start tab, profile photo (camera), About screen.
- Adaptive layouts at 600 px (restaurants, visits); usable with the largest system font.
- Sealed `ApiException` with a message per kind, including TLS certificate errors.
- 48 tests; `USE_FAKES=true` runs the whole app offline.
