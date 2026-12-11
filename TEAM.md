# TEAM

## Backend
- Catalogue: `https://sandyq.dev.qrpay.kz/api/items` (public catalogue API, read-only)
- Collection: MockAPI.io — base URL: `https://6b1c088811ecea21e8b7cb5d.mockapi.io`
  (resource `visits`, list at `/visits`; the host is set in `env/prod.json`)
- Login: https://dummyjson.com/auth/login (test account emilys / emilyspass)

## Owners
| Area | Owner | Reviewer |
|---|---|---|
| core/api | Ert15 | (solo) |
| core/storage | Ert15 | (solo) |
| features/catalogue | Ert15 | (solo) |
| features/collection | Ert15 | (solo) |
| features/auth | Ert15 | (solo) |
| features/settings | Ert15 | (solo) |
| test/ | Ert15 | (solo) |
| release | Ert15 | (solo) |

Split chosen: individual project, Ert15 owns and demos every area.

## Workflow
- Branches: `feature/<name>`; every change goes through a pull request.
- Individual project: no partner review; Ert15 merges.

## Contributions
Paste the output of `git shortlog -sn` on the day of the defence:

```
(paste here)
```

## Decisions
See [docs/decisions.md](docs/decisions.md); replace each owner placeholder with a
team member's name.
