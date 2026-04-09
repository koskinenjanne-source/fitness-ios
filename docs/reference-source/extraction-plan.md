# iOS Companion Extraction Plan

Date: 2026-04-09
Issue: #77
Status: Approved for execution packaging

## 1. What this plan fixes

Issue #77 exists because the phase-1 iOS companion work was delivered across several historical issue branches, but there is still no shippable standalone repo, no hosted mobile API, no signing path, and no CI/CD path.

This document turns that broad extraction request into a concrete shipping package with:
- a confirmed target repo name
- a repo-truth extraction boundary
- a confirmed backend hosting shape
- a signing and TestFlight path
- explicit CI/CD phases
- an ordered delivery sequence

## 2. Repo-truth grounding

### 2.1 Current truth on `origin/main`

`origin/main` at `ee1797b` does **not** contain the phase-1 iOS app or the mobile backend implementation branches. Extracting from `main` alone would lose the existing work.

### 2.2 Source artifacts that actually exist in git

| Area | Source ref | Repo-truth note |
|---|---|---|
| Product spec | `343681f` | `docs/ios/phase-1-spec.md` defines the 5-tab product and UX contract. |
| API contract | `d8cb5c3` | `docs/ios/api-contract.md` defines the intended `/api/v1/mobile/*` surface. |
| Backend seed | `8d3ae4c` + `51b4296` | TypeScript Express backend skeleton with nutrition, training, and body routes. |
| Messages screen + API spike | `51df800` | Adds `ios/` app files plus a Python `api_server/` spike and `messages_briefings_feed` view. |
| Today screen snapshot | `caa020d` | Large SwiftUI Today implementation in the proper `ios/` tree. |
| Progress screen snapshot | `b29238f` | Adds `ProgressViewModel` and the strongest current Progress implementation. |
| Plans screen snapshot | `fa13710` | Strongest current Plans implementation. |
| Shopping screen + shopping backend | `471614f` / `8114e9f` | Adds shopping models/view model/UI and TypeScript shopping endpoints. |
| First shell attempt | `c8fde82` | Shell landed under `.worktrees/issue-42-ios-shell/ios/...`; do **not** use this path as the extraction base. |

### 2.3 Important inconsistencies that must be resolved during extraction

1. **The app work is not on one canonical branch.**
   The screen implementations are spread across issue branches and need deliberate consolidation.

2. **There are two backend directions.**
   - TypeScript Express in `packages/backend`
   - Python `aiohttp` spike in `api_server/`

3. **The contract and code do not currently match.**
   The contract expects `/api/v1/mobile/*`, while historical implementations use mixed `/api/nutrition`, `/api/body`, `/api/training`, `/api/shopping-list`, and `/api/messages` paths.

4. **Database ownership should not move.**
   The fitness database schema, migrations, canonical views, and ingestion pipelines remain owned by `fitness-system`.

## 3. Confirmed target repo

**Confirmed repo:** `koskinenjanne-source/fitness-ios`

Reasoning:
- directly matches the issue wording
- available on GitHub as of 2026-04-09
- clear separation from `fitness-system`
- broad enough to hold both the iOS app and its mobile API without implying Android or web scope

## 4. Confirmed extraction boundary

### 4.1 Moves into `fitness-ios`

The new repo owns:
- the iOS app source tree under `ios/`
- the XcodeGen/Xcode project and app assets
- the consolidated mobile API service, rooted as `backend/` (moved from `packages/backend`)
- mobile-only unit/integration tests
- deployment manifests and runtime config examples for the mobile API
- GitHub Actions for PR validation, backend deploy, and iOS/TestFlight delivery
- mobile-specific docs (setup, env, release, smoke test checklist)

### 4.2 Stays in `fitness-system`

The current repo remains the source of truth for:
- PostgreSQL schema and migrations
- canonical DB views and read models
- ingestion scripts and data repair tooling
- chart pipeline and reporting automation
- OpenClaw agent/runtime/operator tooling
- cross-product planning docs

### 4.3 Boundary rule

`fitness-ios` may **query** canonical DB views and tables through its backend, but it does not become the owner of the database schema. Any DB changes needed for mobile still land first in `fitness-system` and are versioned there.

That means the extraction is **app + mobile API + delivery tooling**, not **app + database ownership**.

## 5. Canonical implementation choices

### 5.1 Backend runtime

**Canonical backend for extraction: TypeScript Express**

Why:
- issue #41 already created the strongest reusable mobile API base in TypeScript
- shopping support already extends that same backend line
- the Python `api_server/` in issue #47 is useful as a feature spike, but it forks the stack and should be ported, not preserved as the long-term runtime
- a single Node/TypeScript backend is simpler to test, containerize, and deploy with GitHub Actions

### 5.2 App bootstrap base

Use the proper `ios/` tree from the later issue branches, not the earlier accidental `.worktrees/...` path.

### 5.3 Contract alignment

The extracted backend must expose the versioned mobile surface from `docs/ios/api-contract.md`:
- `GET /api/v1/mobile/today`
- `POST /api/v1/mobile/nutrition/log`
- `POST /api/v1/mobile/weight/log`
- `GET /api/v1/mobile/progress`
- `GET /api/v1/mobile/plans/training`
- `GET /api/v1/mobile/plans/nutrition`
- `GET /api/v1/mobile/shopping-list`
- `PATCH /api/v1/mobile/shopping-list/:id/items/:itemId`
- `GET /api/v1/mobile/messages`

Historical route names are migration input only, not the shipping API.

## 6. Confirmed backend hosting shape

### 6.1 Production shape

**Production shape:**
- **Database:** Aiven PostgreSQL remains the system-of-record database
- **Mobile API runtime:** small containerized service on **Fly.io** in an EU region
- **Transport:** TLS-only external HTTPS API
- **Config:** secrets supplied by host env vars and GitHub Actions deploy secrets

### 6.2 Why this is the confirmed shape

The issue body says "Aiven (or similar)" and prefers Aiven because the DB already lives there. Repo truth supports keeping Aiven as the managed database, but the mobile API itself still needs an application runtime. The extraction package therefore treats **Aiven as the persistent data layer** and **Fly.io as the app host**.

### 6.3 Fallback shape

Temporary fallback only:
- Janne's MacBook hosts the API locally
- remote access via tunnel/HTTPS

This is acceptable for short-lived validation, but not the target ship path.

## 7. Signing and TestFlight path

### 7.1 App identity

- **App name:** `FitnessCompanion`
- **Bundle identifier:** `com.koskinenjanne.fitnesscompanion`
- **Distribution target:** internal TestFlight only for the first release

### 7.2 Signing path

1. Create the App Store Connect app `FitnessCompanion`
2. Register the bundle ID `com.koskinenjanne.fitnesscompanion`
3. Use Xcode automatic signing for the first successful local archive on Janne's Mac
4. After the first clean archive, store the reusable signing/auth material in GitHub secrets:
   - `APPLE_TEAM_ID`
   - `APP_STORE_CONNECT_ISSUER_ID`
   - `APP_STORE_CONNECT_KEY_ID`
   - `APP_STORE_CONNECT_PRIVATE_KEY`
   - any required certificate/profile material if automation moves beyond automatic signing

### 7.3 TestFlight path

- **First build:** manual archive/upload from Janne's Mac to remove signing ambiguity
- **Repeatable build path:** GitHub Actions manual-dispatch release workflow uploads to internal TestFlight after backend prod health passes
- **Push notifications/APNs:** not required to unblock the first internal TestFlight build; polling-based Messages remains valid for the first shippable internal release

## 8. CI/CD phases

### Phase A — PR validation

Trigger: every PR in `fitness-ios`

Checks:
- backend install, lint/typecheck, and unit tests
- backend contract tests against fixture responses
- Xcode project generation validation
- Swift build/test on `macos-latest`
- smoke check that required env vars are documented

Outcome: no PR merges without a buildable app tree and green backend tests.

### Phase B — backend deploy

Trigger: merge to `main`

Checks and actions:
- build backend container
- deploy to Fly.io
- run `/health` and a minimal `/api/v1/mobile/messages` or `/today` smoke probe
- keep production URL in repo docs and GitHub environment config

Outcome: hosted API is no longer tied to Janne's laptop.

### Phase C — release candidate build

Trigger: manual dispatch or `release/*` tag

Checks and actions:
- point the app at the production/staging API base URL
- build signed archive on macOS runner
- retain archive and build logs as workflow artifacts

Outcome: repeatable signed app binary.

### Phase D — TestFlight promotion

Trigger: manual approval after Phase C succeeds

Checks and actions:
- upload signed build to internal TestFlight
- attach release notes / known issues
- run a short smoke checklist on install, Today load, Progress load, Plans load, Shopping load, Messages load

Outcome: first real internal distribution channel exists.

## 9. Delivery sequence

The extraction work should happen in this order:

1. **#82** create the dedicated repo and import a clean canonical app/backend baseline from the historical branches
2. **#83** consolidate the iOS source tree into a single buildable project
3. **#84** consolidate the mobile backend onto the TypeScript path and port the messages feed there, while aligning the backend to the versioned phase-1 mobile contract
4. **#85** deploy the backend to the hosted runtime against Aiven PostgreSQL
5. **#86** configure signing and produce the first local archive
6. **#87** add CI/TestFlight automation on top of the now-working manual path
7. **#88** ship the first internal TestFlight build and capture smoke-test evidence

## 10. Exit criteria for issue #77 follow-through

The follow-up delivery chain is complete when all of the following are true:
- `koskinenjanne-source/fitness-ios` exists and contains a buildable canonical source tree
- the mobile backend runs outside Janne's laptop against Aiven PostgreSQL
- the app can reach the hosted API with the versioned contract
- the project has a documented and repeatable signing path
- a GitHub Actions release path exists for backend deploy and TestFlight upload
- at least one internal TestFlight build has been uploaded and smoke-tested

## 11. Risks to watch

- screen branches contain overlapping shell files, so naïve cherry-picks will conflict
- the messages feature currently lives on a Python spike, so backend consolidation is mandatory
- the API contract is broader than the existing historical endpoints, so contract reconciliation must happen before mobile integration is called done
- if DB changes are duplicated into `fitness-ios`, schema ownership will become ambiguous; keep DB ownership in `fitness-system`
