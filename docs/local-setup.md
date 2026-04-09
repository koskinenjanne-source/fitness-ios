# Local setup

## Prerequisites

- Xcode + Xcode command line tools
- [XcodeGen](https://github.com/yonaskolb/XcodeGen)
- Node.js 20+
- npm

## Generate the Xcode project

From the repo root:

```bash
xcodegen generate
```

This should create `FitnessCompanion.xcodeproj` from `project.yml`.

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
