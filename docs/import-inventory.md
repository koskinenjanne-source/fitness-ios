# Import inventory for issue #82

This repository was created as the canonical baseline import for `koskinenjanne-source/fitness-system` issue #82.

## Imported source refs

| Source ref | Imported material | Notes |
|---|---|---|
| `343681f` | `docs/reference-source/phase-1-spec.md` | Phase-1 product and UX spec. |
| `d8cb5c3` | `docs/reference-source/api-contract.md` | Mobile API contract reference. |
| `8114e9f` | `FitnessCompanion/`, `.gitignore`, `project.yml` | Latest proper `ios/` tree snapshot with Today, Progress, Plans, Shopping, and Messages tabs present in one baseline tree. |
| `8114e9f` | `backend/` | Strongest TypeScript backend seed line available in the historical refs, including shopping endpoints and the TypeScript fixes from `51b4296`. |
| `1007811` | `docs/reference-source/extraction-plan.md` | Execution grounding copied from the parent repo. |

## Historical refs used as provenance inputs

These refs informed the extraction boundary and provenance, even when their files were not copied directly into the baseline tree:

- `8d3ae4c`: initial TypeScript Express backend seed
- `51b4296`: TypeScript query interface fix carried forward into the `8114e9f` backend state
- `51df800`: Messages screen/API spike, useful provenance but not used as the shipping baseline because it split into a Python `api_server/` path and a different SwiftUI structure
- `caa020d`: Today screen snapshot provenance
- `b29238f`: Progress screen snapshot provenance
- `fa13710`: Plans screen snapshot provenance
- `471614f`: first Shopping screen/backend snapshot provenance

## Explicit exclusions

- The accidental historical path `.worktrees/issue-42-ios-shell/ios/...` was **not** used as the shipping baseline.
- The Python spike under `api_server/` from `51df800` was **not** imported as the canonical backend runtime.
- Database schema ownership, migrations, and canonical views remain in `fitness-system`.

## Local adjustments made during bootstrap

These are minimal repo-local adjustments on top of the imported baseline:

- bundle identifier updated to `com.koskinenjanne.fitnesscompanion`
- backend package name updated to `@fitness-ios/backend`
- README and setup/provenance docs added for standalone repo truth
