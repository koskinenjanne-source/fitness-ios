# CI/CD Pipeline — Fitness iOS

## Workflows

### 1. PR Validation (`.github/workflows/pr-validation.yml`)

**Trigger:** every PR to `main`

**Jobs:**
- **Backend:** `npm ci` → typecheck → build → test
- **iOS:** XcodeGen generate → xcodebuild for simulator (no signing required)

**Required to pass before merge.**

### 2. Deploy Backend (`.github/workflows/deploy-backend.yml`)

**Trigger:** push to `main` touching `backend/**`, or manual dispatch

**Jobs:**
1. Validate (same as PR checks)
2. Deploy to Fly.io via `flyctl deploy --remote-only`
3. Health check: `GET /health` returns `{ status: "ok" }`
4. Smoke test: `GET /api/v1/mobile/messages` returns 200

**Environment:** `production` (requires secrets)

### 3. Release & TestFlight (`.github/workflows/release-testflight.yml`)

**Trigger:** manual dispatch only (`workflow_dispatch`)

**Jobs:**
1. **Build:** XcodeGen → archive → export IPA → upload as artifact (30-day retention)
2. **TestFlight gate:** Only runs if `upload_to_testflight` is set to `"true"` AND the `testflight` environment is approved

**The manual gate is explicit:** `workflow_dispatch` + `upload_to_testflight` choice + `testflight` environment protection rules.

## Required Secrets

Configure in GitHub repo → Settings → Secrets and variables → Actions:

| Secret | Used by | Description |
|--------|---------|-------------|
| `FLY_API_TOKEN` | deploy-backend | Fly.io API token (`flyctl auth token`) |
| `APPLE_TEAM_ID` | release-testflight | Apple Developer Team ID |
| `APP_STORE_CONNECT_ISSUER_ID` | release-testflight | App Store Connect API issuer ID |
| `APP_STORE_CONNECT_KEY_ID` | release-testflight | App Store Connect API key ID |
| `APP_STORE_CONNECT_PRIVATE_KEY` | release-testflight | App Store Connect API private key (.p8 content) |

## Required Variables

| Variable | Used by | Description |
|----------|---------|-------------|
| `BACKEND_URL` | deploy-backend | Public URL of the deployed backend (e.g. `https://fitness-ios-backend.fly.dev`) |

## Required Environments

Configure in GitHub repo → Settings → Environments:

| Environment | Protection | Purpose |
|-------------|-----------|---------|
| `production` | Optional: require approval | Backend deploys |
| `testflight` | Recommended: require approval | TestFlight uploads — prevents accidental distribution |

## Deployment Architecture

```
GitHub Actions → flyctl deploy → Fly.io (ams) → Aiven PostgreSQL
                                      ↑
                              TLS termination
                                      ↑
                              iOS app (TestFlight)
```

## Setup Steps

1. Install Fly.io CLI: `brew install flyctl`
2. Auth: `flyctl auth login`
3. Create app: `flyctl apps create fitness-ios-backend`
4. Set secrets: `flyctl secrets set DATABASE_URL="postgres://..."`
5. Add `FLY_API_TOKEN` to GitHub secrets
6. Add Apple signing secrets to GitHub secrets
7. Set `BACKEND_URL` GitHub variable
8. Push to `main` to trigger first deploy
