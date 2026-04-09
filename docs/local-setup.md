# Local setup

## Prerequisites

- Full Xcode app installed, not just Command Line Tools
- Xcode command line tools
- [XcodeGen](https://github.com/yonaskolb/XcodeGen)
- Node.js 20+
- npm

## Generate the Xcode project

From the repo root:

```bash
xcodegen generate
```

This creates `FitnessCompanion.xcodeproj` from `project.yml` and should leave you with one app target named `FitnessCompanion`.

## Point command-line tooling at full Xcode

If `xcodebuild` reports that the active developer directory is a Command Line Tools instance, switch it to the Xcode app first:

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
```

Then verify:

```bash
xcodebuild -version
```

## Build the app target

After `xcodegen generate` and a valid Xcode selection:

```bash
xcodebuild -project FitnessCompanion.xcodeproj \
  -scheme FitnessCompanion \
  -sdk iphonesimulator \
  -configuration Debug \
  build
```

This is the truthful local proof path for issue #83.

## Run the backend seed

```bash
cd backend
npm install
npm run typecheck
npm run dev
```

The backend listens on `http://localhost:3001` by default and exposes the historical seed routes:

- `GET /health`
- `/api/nutrition/*`
- `/api/training/*`
- `/api/body/*`
- `/api/shopping-list/*`

## Notes

- The versioned `/api/v1/mobile/*` surface is planned follow-up work in the extraction train.
- `DEVELOPMENT_TEAM` remains blank in `project.yml`; set it locally when signing from Xcode.
- `docs/app-audit.md` records the single-target shell and the currently truthful screen reachability.
