# PROPOSAL — Restaurant Finder

> Status: submitted for approval. Individual project (one student, owner of every area).

## The user and the sentence
A student in Almaty looks for a restaurant, saves every visit with the bill and a
rating, and sees where they eat most and how much they spend.

## Features (each a folder under lib/features/, one owner each)
| Feature | What it does | Owner |
|---|---|---|
| catalogue | list + search + detail of restaurants, offline cache | Ert15 |
| collection | "Мои визиты": create / read / update / delete visits | Ert15 |
| auth | login, token, sign out, 401 → login | Ert15 |
| settings | profile photo, dark mode, start tab, About | Ert15 |

## Screens (7)
| Screen | Shows | States |
|---|---|---|
| Login | username, password | idle, busy, error |
| Restaurants (Tape) | search + list/grid, my visit count per restaurant | loading, error, empty, data, stale |
| Restaurant detail (Detal) | photo, description, address, my visits here | data |
| Visit form | create / edit a visit | validation, saving, error |
| My visits | list of visits, edit, delete with confirmation | loading, error, empty, data |
| Profile / settings | photo, dark mode, start tab, sign out | data |
| About | version, mode, environment, host | loading, data |

## Data
- Catalogue (public/read-only): Sandyq API `https://sandyq.dev.qrpay.kz/api/items`
  — public catalogue API of restaurants (read-only).
  Answer shape `{"data": [...]}`.
  Model `ReasstaransList`
  (id, name, description, address, nested `images[].path`).
- Collection (CRUD): MockAPI.io resource `visits`, base URL `https://6b1c088811ecea21e8b7cb5d.mockapi.io` (list: `/visits`).
  Model `Visit` (id, restaurantId, restaurantName, address, visitDate, amount, rating, notes).
- Login: https://dummyjson.com/auth/login.
- Join (F5): `RestaurantWithVisits` — a restaurant plus my visits there
  (count, average rating, last visit).

## Storage and device
- token → flutter_secure_storage
- dark mode, start tab, photo path → shared_preferences (read before runApp)
- restaurants cache → file in the documents folder (with the save time)
- camera → profile photo (permission flow with `permanentlyDenied`)

## Split
Individual project: Ert15 owns and demos all four features, core/, tests and the release (see `TEAM.md`).

## Risks
1. The Sandyq API may be unavailable → fallback: a public API from the
   public-apis list with the same `{id, name, description, address, images}` mapping,
   or the fakes with `USE_FAKES=true` for the demo.
2. No internet in the exam room → the whole demo runs with `--dart-define=USE_FAKES=true`.
