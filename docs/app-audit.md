# App consolidation audit

Issue: #83
Date: 2026-04-09

## Canonical app target

The standalone repo now has one canonical iOS application target:

- target: `FitnessCompanion`
- project source: `project.yml`
- generated project: `FitnessCompanion.xcodeproj`
- app root: `FitnessCompanion/Sources/App/FitnessCompanionApp.swift`
- shell: `FitnessCompanion/Sources/Views/ContentView.swift`

There are no duplicate app shells, duplicate targets, or alternate imported `ios/` trees in the standalone repo. The accidental historical `.worktrees/...` shell path was not carried into this repository.

## Reachability audit

All five phase-1 tabs are reachable from the single root `TabView` in `ContentView.swift`:

1. `TodayView`
2. `ProgressTabView`
3. `PlansView`
4. `ShoppingView`
5. `MessagesView`

Each tab owns its own `NavigationStack`, so tab context is preserved while drilling into available detail views.

## Truthful current gaps

This consolidation issue preserves one buildable app tree, but it does not claim full product parity with the original phase-1 spec yet.

Currently implemented as demo/read-only placeholders or reduced scope:

- Today: static mock data, no write actions for meal or weight logging yet
- Progress: placeholder chart block, no real chart rendering or range selector yet
- Plans: simple list/detail placeholders, not the full plan → week → day hierarchy yet
- Shopping: strongest current screen, with local/mock fallback and check-off behavior
- Messages: read-only inbox/detail flow with mock data, no filters, unread toolbar, or push integration yet

These gaps should stay visible and be handled by later extraction issues rather than implied as complete in this issue.
