# iOS Companion App — Phase 1 Product Spec & UX Architecture

**Version:** 1.0  
**Date:** 2026-04-05  
**Status:** Draft  
**Parent Epic:** #38 — iOS Companion App

---

## 1. Target User & Use Cases

### Primary User
**"The Consistent Tracker"** — a fitness-aware individual who already logs workouts, meals, or body metrics regularly, but wants a frictionless daily-read surface to stay aligned with their plan without opening a spreadsheet or desktop app.

Secondary: A person who has received a coaching plan or meal plan from a trainer/coaching system and needs to follow it daily with minimal cognitive overhead.

### Core Use Cases

| # | Use Case | Frequency |
|---|----------|-----------|
| UC-1 | Check today's planned workout and follow it | Daily |
| UC-2 | See current weight / trend vs goal | Daily |
| UC-3 | View today's nutrition targets and log meals | Daily |
| UC-4 | Read the morning briefing / AI insight | Daily (1–2×) |
| UC-5 | Check the shopping list before grocery run | Weekly (1–3×) |
| UC-6 | Review upcoming training phases / periodization | Weekly |
| UC-7 | Receive a push notification briefing and open it in-app | As-scheduled |

### Non-Goals (Explicit)
- The app does **not** allow users to create or edit plans (read-only).
- The app does **not** replace the web dashboard for coaches or admins.
- The app does **not** support real-time chat with a coach (messaging is broadcast/briefing style only).
- The app does **not** handle billing, subscription, or account management.

---

## 2. Information Architecture

### Navigation Model
**UITabBarController** with 5 tabs. No nested navigation beyond modal pushes on each tab. The app opens to the **Today** tab by default.

```
┌──────────┬────────────┬────────┬──────────────┬────────────┐
│  Today   │  Progress  │ Plans  │ Shopping List│  Messages  │
└──────────┴────────────┴────────┴──────────────┴────────────┘
```

Each tab has its own `UINavigationController` so users can drill into detail cards without losing tab context.

---

## 3. Screen Specifications

### Screen 1 — Today / Home

**Purpose:** The landing screen. One-glance summary of what the user needs to do and know today.

**Layout (top to bottom):**
1. **Status bar strip** — Shows: today's date, user name, and a health-kit sync indicator (green dot = synced).
2. **Greeting card** — Time-aware greeting ("Good morning, [Name]") with a one-line AI insight or headline message of the day. Source: latest briefing or AI summary from the system.
3. **Today's Workout card** — Shows: workout name, estimated duration, primary focus tags (e.g., "Upper Body", "Hypertrophy"). Tap → expands to full exercise list (read-only). AI badge: "AI tip: Pace yourself on the eccentric phase."
4. **Nutrition snapshot card** — Shows: today's calorie target vs current logged (e.g., "1,420 / 2,200 kcal"), protein target vs current (e.g., "120g / 160g"). Circular progress rings.
5. **Body metrics card** — Shows: latest weight, body-fat % if tracked, trend arrow vs 7 days ago.
6. **Quick-actions footer** — Two buttons: "Log Meal" (opens meal-log modal), "Log Weight" (opens weight-entry modal). **Note:** logging is write-enabled in phase 1 — this is an exception to the read-only rule for personal data entry.

**AI Analysis Placement:**  
- The greeting card displays the latest AI-generated daily insight. No deep AI analysis on this screen — just the headline.
- A small "AI insight" chip appears on the workout card if the AI service has generated a tip for today's session.

**Pull-to-refresh** syncs all data from the API.

---

### Screen 2 — Progress

**Purpose:** Visual history of the user's body metrics and training compliance over time.

**Layout (top to bottom):**
1. **Metric selector** — Segmented control: Weight | Body Fat % | Muscle Mass | Photos (future). Changes the chart below.
2. **Trend chart** — Line chart (last 30 days default, toggleable: 7d / 30d / 90d / 1yr). Shows actual values as dots connected by a line. Goal line shown as a dashed horizontal reference.
3. **AI insight block** — Appears below the chart. Contains the AI-generated analysis of the trend (e.g., "Your weight has plateaued for 12 days. Consider a slight caloric adjustment."). Styled as a distinct card with an AI badge.
4. **Weekly summary card** — Simple stats: workouts completed this week (X/4), average protein intake %, average sleep score.
5. **Achievement badges** — Small icon badges for streaks and milestones (e.g., "7-day logging streak", "First 100kg deadlift logged").

**AI Analysis Placement:**  
- Primary AI block is #3 (trend analysis). This is the most important AI feature on this screen.
- AI badge also appears on the achievement card if a milestone was detected by AI.

**Non-Phase-1 on this screen:** Progress photos viewer (Phase 2), custom goal setting (Phase 3).

---

### Screen 3 — Plans

**Purpose:** Browse all active and upcoming training and nutrition plans.

**Layout:**
1. **Plan type filter** — Segmented control: Training | Nutrition | All
2. **Active Plan card** — Full-width card showing the currently active training or nutrition plan. Shows: plan name, phase name, week X of Y, start/end dates.
   - Tap → drill-down to week view.
   - Week view tap → day view with individual exercises or meal items.
3. **Upcoming Plans section** — Scrollable list of future plans (if periodization is configured). Shows: plan name, start date, goal.
4. **Plan history** — Collapsed section showing past completed plans.

**AI Analysis Placement:**  
- A small "AI Recommended" badge on the currently active phase when the system has ranked it based on user recovery data.
- No AI summary on the plans list itself.

**Drill-down depth (Phase 1):**
- Plan → Week → Day → Exercise/Meal item (read-only details: sets, reps, weight, or meal macros/food items).
- Editing is not available in Phase 1.

**Non-Phase-1 on this screen:** Plan switching, plan customization, workout logging within the app.

---

### Screen 4 — Shopping List

**Purpose:** A smart shopping list generated from the active nutrition plan. Read-only; the user checks items off as they shop.

**Layout:**
1. **Source attribution strip** — "Generated from: [Nutrition Plan Name] — Week X". Tap to navigate to the source plan.
2. **List sections** — Grouped by food category (Produce, Protein, Dairy, Grains, Pantry, Other). Each item shows: quantity, unit, item name, optional note (e.g., "organic if available").
3. **Check-off interaction** — Standard UITableView swipe-to-check. Checked items move to a "Acquired" collapsed section at the bottom.
4. **Sync status** — Shows when the list was last regenerated from the plan (e.g., "Updated 2 hours ago").
5. **Manual clear** — "Clear Acquired Items" button at bottom of acquired section.

**AI Analysis Placement:**  
- None on this screen. The list is data-driven from the meal plan. AI substitution suggestions (e.g., "Swap Greek yogurt for skyr for lower sugar") are a Phase 2 feature.

**Non-Phase-1 on this screen:** Adding custom items, editing quantities, sharing the list.

---

### Screen 5 — Messages / Briefings

**Purpose:** A chronological feed of all scheduled briefings and AI-generated messages sent to the user.

**Layout:**
1. **Channel filter** — Horizontal scroll: All | Morning Briefing | AI Insights | Coach Notes | System
2. **Message feed** — Reverse-chronological list of briefing cards. Each card shows:
   - Sender icon + channel label (e.g., "AI Insights")
   - Timestamp (relative: "Today at 7:02 AM" or "Yesterday")
   - Title / subject line
   - Preview text (2 lines, truncated)
   - Tap → full message view (modal or push)
3. **Full message view** — Renders rich text, markdown, and inline data visualizations (e.g., a mini chart embedded in a briefing).
4. **Unread indicator** — Blue dot on unread cards; "Mark all as read" in toolbar.
5. **Scheduled delivery badge** — On messages that were part of a scheduled campaign, show: "Scheduled: Daily 7:00 AM" badge.

**Push notification integration:**
- When a new briefing is pushed, the app shows a notification. Tapping it opens the app directly to this Messages tab and highlights the new message.
- The tab bar badge shows unread count.

**AI Analysis Placement:**  
- AI Insights channel messages are themselves AI-generated content.
- No additional AI overlay on this screen.

**Non-Phase-1 on this screen:** Replying to messages, composing new messages, rich media attachments beyond text and inline charts.

---

## 4. Phase 1 vs Phase 2+ Boundaries

### Phase 1 — MVP (This Spec)
- Read-only browsing of all plans, progress data, and briefings.
- Personal write actions limited to: log meal, log weight, check off shopping items.
- 5-tab navigation with drill-down to day/exercise level.
- AI daily insight on Today/Home and AI trend analysis on Progress.
- Push notifications for scheduled briefings with in-app tap-through.
- Basic onboarding (name, goal weight, current weight, notification permissions).

### Phase 2 — Engagement Layer
- Progress photos viewer with before/after slider.
- In-app workout logging (mark workout complete, log sets/reps).
- AI meal substitution suggestions in Shopping List.
- Interactive AI coach chat (QA against knowledge base).
- Plan switching / enrollment by the user.
- Weekly summary digest notification.

### Phase 3 — Social & Coaching
- Coach messaging (two-way).
- Client progress sharing with coach.
- Workout video attachments.
- Custom goal setting via app.
- Apple Watch / HealthKit integration for automatic sleep and activity sync.

---

## 5. AI Analysis UI Placement Summary

| Screen | AI Feature | UI Location |
|--------|------------|-------------|
| Today | Daily AI insight headline | Greeting card |
| Today | Workout AI tip badge | Workout card header |
| Progress | Trend AI analysis block | Below trend chart, styled card |
| Progress | AI milestone detection badge | Achievement card |
| Plans | AI recommended phase badge | Active plan card |
| Shopping List | (None in Phase 1) | — |
| Messages | (Messages themselves are AI-generated) | — |

AI-generated text should always be visually distinguished:
- Use a consistent "AI" badge / chip (pill shape, soft purple or blue tint).
- AI cards should have a slightly different background tint to set them apart from data cards.

---

## 6. Scheduled Briefings — In-App Presentation

### Delivery Model
Briefings are composed and scheduled server-side (e.g., via a campaign/automation tool). They are delivered to the app via the API as messages with a `scheduled_for` timestamp and a `channel` tag.

### In-App Behavior
1. The app polls the messages endpoint on launch and every 5 minutes when foregrounded.
2. When a new briefing arrives, a push notification is sent (APNs).
3. The user taps the notification → app opens to **Messages tab** → new message is highlighted and scrolled into view.
4. The **tab bar badge** shows unread count across all channels.
5. Scheduled delivery is shown as a badge on the message card: "Scheduled: Daily 7:00 AM" — this informs the user that this message is part of a recurring scheduled delivery, not a one-off.

### Message Card States
- **Unread:** Blue dot indicator, bold title.
- **Read:** No dot, regular weight title.
- **Scheduled badge:** Shown on cards that are part of a recurring scheduled campaign.

### No Real-Time Chat in Phase 1
Two-way messaging between user and coach is Phase 3. Phase 1 briefings are broadcast-style.

---

## 7. Technical Constraints

- **Read-only by default** except for explicitly listed personal data logging actions.
- All API data consumed from the mobile read models defined in the API contract (Issue #40).
- Notifications via APNs; the app must request notification permission on first launch.
- All screens must support Dynamic Type for accessibility.
- Minimum iOS version: iOS 16 (to leverage modern SwiftUI/UIKit features efficiently).
- App must function in airplane mode for previously cached data (briefings cached locally).

---

## 8. Open Questions & Decisions

| # | Question | Proposed Decision |
|---|----------|-------------------|
| Q1 | Should the Shopping List allow reordering? | Phase 1: No. Default order is by category. |
| Q2 | How deep should Plan drill-down go in Phase 1? | Day → Exercise/Meal item. No set-level editing. |
| Q3 | Is there a search function on Messages? | Phase 1: No. Scroll and filter by channel only. |
| Q4 | Should Progress show sleep data? | Phase 2 (requires HealthKit / data pipeline). |
| Q5 | How many past plans shown in Plan history? | Last 3 completed plans. |

---

*Spec owner: Architect / Executor*  
*Next step: Implement API contract (Issue #40) before UI development begins.*
