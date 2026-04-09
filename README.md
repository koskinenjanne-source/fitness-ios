# fitness-ios

Standalone iOS companion app and mobile API baseline extracted from `koskinenjanne-source/fitness-system` for issue #82.

## What is here

- `FitnessCompanion/`: canonical single-target SwiftUI app tree
- `project.yml`: XcodeGen project definition for one `FitnessCompanion` iOS application target
- `backend/`: canonical TypeScript mobile API seed
- `docs/reference-source/`: copied source-of-truth docs from the parent repo
- `docs/import-inventory.md`: exact import provenance for this baseline
- `docs/app-audit.md`: consolidation notes and current screen reachability
- `docs/local-setup.md`: local setup and verification steps

## Current baseline status

This repository is intentionally a truthful baseline import, not the full consolidation promised by later issues in the extraction train.

Included now:
- single canonical `FitnessCompanion` app target rooted in the proper historical `ios/` tree, not the accidental `.worktrees/...` path
- TypeScript backend seed with nutrition, training, body, and shopping routes
- product/API reference docs copied from the parent repo
- explicit documentation for current tab reachability and deferred phase-1 gaps

Explicitly not yet complete here:
- route alignment to `/api/v1/mobile/*`
- Messages backend consolidation from the Python spike
- full app/backend reconciliation across every historical screen branch
- hosted deployment, signing, and TestFlight automation

Those follow in issues #83 through #88.
