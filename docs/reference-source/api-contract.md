# iOS App — Mobile Read Models & API Contract

**Version:** 1.0  
**Date:** 2026-04-05  
**Status:** Draft  
**Parent Epic:** #38 — iOS Companion App  
**API Contract Issue:** #40  

---

## 1. Overview

The iOS app consumes data through curated REST endpoints that surface mobile-specific read models. Mobile clients **do not** query PostgreSQL directly and are not coupled to internal schema details.

All endpoints:
- Return `application/json`
- Use ISO 8601 timestamps in UTC
- Support `?date=YYYY-MM-DD` for date-scoped requests
- Return appropriate HTTP status codes with consistent error envelopes
- Are prefixed with `/api/v1/mobile/` in this contract

**Base URL:** `https://<host>/api/v1/mobile`

---

## 2. Screen-to-Endpoint Map

| Screen | Primary Endpoint | Write Actions |
|--------|------------------|----------------|
| Today | `GET /today` | `POST /nutrition/log`, `POST /weight/log` |
| Progress | `GET /progress?metric=weight&period=30d` | — |
| Plans | `GET /plans/training`, `GET /plans/nutrition` | — |
| Shopping List | `GET /shopping-list` | `PATCH /shopping-list/:id/items/:itemId` |
| Messages | `GET /messages?channel=all&limit=20` | — |

---

## 3. Endpoint Specifications

---

### 3.1 `GET /today`

Returns the data needed for the Today/Home screen.

**Source tables/views:** `today_dashboard`, `training_plan_today`, `nutrition_daily`

**Query parameters:**

| Param | Type | Default | Notes |
|-------|------|---------|-------|
| `date` | `YYYY-MM-DD` | today | Date to fetch dashboard for |

**Response — `200 OK`:**

```json
{
  "date": "2026-04-05",
  "user": {
    "display_name": "Janne",
    "timezone": "Europe/Helsinki"
  },
  "weight": {
    "value_kg": 82.4,
    "trend_7d": -0.3,
    "trend_direction": "down"
  },
  "nutrition": {
    "target_kcal": 2200,
    "logged_kcal": 1420,
    "target_protein_g": 160,
    "logged_protein_g": 120,
    "target_carbs_g": 220,
    "logged_carbs_g": 140,
    "target_fat_g": 73,
    "logged_fat_g": 48,
    "remaining_kcal": 780
  },
  "workout": {
    "planned_session_id": 1047,
    "session_name": "Upper Body Hypertrophy",
    "focus": "Upper Body",
    "planned_time_note": "18:00",
    "status": "planned",
    "exercise_count": 6,
    "estimated_duration_min": 60,
    "ai_tip": "Pace yourself on the eccentric phase.",
    "exercises": [
      {
        "set_no": 1,
        "exercise_name": "Bench Press",
        "target_reps": 8,
        "target_weight_kg": 80.0,
        "set_type": "warmup",
        "rir_target": null
      },
      {
        "set_no": 2,
        "exercise_name": "Bench Press",
        "target_reps": 10,
        "target_weight_kg": 75.0,
        "set_type": "working",
        "rir_target": 2
      }
    ]
  },
  "sleep": {
    "last_night_min": 432,
    "sleep_score": 78,
    "hrv_ms": 62,
    "resting_hr": 48
  },
  "activity": {
    "steps": 8432,
    "active_kcal": 420,
    "body_battery_change": 12
  },
  "ai_insight": {
    "headline": "You're on a 5-day logging streak. Keep it up!",
    "channel": "morning_briefing"
  }
}
```

**Empty / no-data state — `200 OK` with empty fields:**

```json
{
  "date": "2026-04-05",
  "workout": null,
  "nutrition": { "target_kcal": null, "logged_kcal": 0, ... },
  "ai_insight": null
}
```

**Refresh expectation:** Pull-to-refresh. Cache locally for offline; show stale indicator if data is > 15 min old.

---

### 3.2 `POST /nutrition/log`

Log a meal entry from the Today screen.

**Request body:**

```json
{
  "date": "2026-04-05",
  "meal_time": "2026-04-05T12:30:00Z",
  "description": "Greek yogurt + blueberries",
  "kcal": 320,
  "protein_g": 22,
  "carbs_g": 38,
  "fat_g": 8,
  "source": "ios_app"
}
```

**Response — `201 Created`:**

```json
{
  "id": 9401,
  "date": "2026-04-05",
  "meal_time": "2026-04-05T12:30:00Z",
  "description": "Greek yogurt + blueberries",
  "kcal": 320,
  "protein_g": 22,
  "carbs_g": 38,
  "fat_g": 8
}
```

**Error — `400 Bad Request`:**

```json
{
  "error": "validation_error",
  "message": "kcal is required and must be a positive integer"
}
```

---

### 3.3 `POST /weight/log`

Log a body weight entry from the Today screen.

**Request body:**

```json
{
  "weight_kg": 82.1,
  "fat_pct": null,
  "source": "ios_app"
}
```

**Response — `201 Created`:**

```json
{
  "date": "2026-04-05",
  "weight_kg": 82.1
}
```

---

### 3.4 `GET /progress`

Returns trend data for the Progress screen.

**Source tables/views:** `body_weight_trend_14d`, `body_metrics_daily`, `nutrition_daily`, `daily_readiness`, `activities`

**Query parameters:**

| Param | Type | Default | Notes |
|-------|------|---------|-------|
| `metric` | `weight \| body_fat \| muscle` | `weight` | Which metric to chart |
| `period` | `7d \| 30d \| 90d \| 1yr` | `30d` | Time range |
| `date` | `YYYY-MM-DD` | today | End date of the range |

**Response — `200 OK`:**

```json
{
  "metric": "weight",
  "period": "30d",
  "data_points": [
    { "date": "2026-03-06", "value": 83.1 },
    { "date": "2026-03-07", "value": 82.9 },
    ...
  ],
  "goal_line": 80.0,
  "latest_value": 82.4,
  "change_from_period_start": -0.7,
  "trend": "slowly_decreasing",
  "ai_analysis": {
    "text": "Your weight has plateaued for 12 days. Consider a slight caloric adjustment.",
    "badge": "AI insight"
  },
  "weekly_summary": {
    "workouts_completed": 3,
    "workouts_target": 4,
    "avg_protein_pct": 87,
    "avg_sleep_score": 74
  },
  "achievements": [
    {
      "type": "streak",
      "label": "7-day logging streak",
      "earned_at": "2026-04-01"
    }
  ]
}
```

**Empty state — `200 OK`:**

```json
{
  "metric": "weight",
  "period": "30d",
  "data_points": [],
  "ai_analysis": null,
  "weekly_summary": null,
  "achievements": []
}
```

---

### 3.5 `GET /plans/training`

Returns training plans for the Plans screen.

**Source tables:** `planned_training_weeks`, `planned_training_sessions`, `planned_training_sets`

**Query parameters:**

| Param | Type | Default | Notes |
|-------|------|---------|-------|
| `status` | `active \| upcoming \| completed` | `active` | Plan status filter |
| `limit` | integer | 10 | Max plans to return |

**Response — `200 OK`:**

```json
{
  "plans": [
    {
      "plan_id": 12,
      "type": "training",
      "name": "Hypertrophy Block 2",
      "phase": "Week 3 of 6",
      "week_start": "2026-03-30",
      "week_end": "2026-04-05",
      "status": "active",
      "sessions": [
        {
          "planned_session_id": 1047,
          "date": "2026-04-05",
          "session_name": "Upper Body Hypertrophy",
          "focus": "Upper Body",
          "planned_time_note": "18:00",
          "status": "planned",
          "exercises": [
            {
              "exercise_name": "Bench Press",
              "target_reps": 10,
              "target_weight_kg": 75.0,
              "set_type": "working",
              "rir_target": 2
            }
          ]
        }
      ]
    }
  ],
  "upcoming": [
    {
      "plan_id": 13,
      "name": "Deload Week",
      "week_start": "2026-04-06",
      "goal": "Recovery before strength block"
    }
  ],
  "history": [
    {
      "plan_id": 11,
      "name": "Hypertrophy Block 1",
      "completed_at": "2026-03-29"
    }
  ]
}
```

**Drill-down — `GET /plans/training/:plan_id/weeks/:week_id`:**

```json
{
  "plan_id": 12,
  "week_id": 45,
  "week_start": "2026-03-30",
  "days": [
    {
      "date": "2026-03-30",
      "day_type": "rest",
      "session": null
    },
    {
      "date": "2026-03-31",
      "day_type": "training",
      "session": {
        "planned_session_id": 1047,
        "session_name": "Upper Body Hypertrophy",
        "focus": "Upper Body",
        "exercises": [...]
      }
    }
  ]
}
```

**Drill-down — `GET /plans/training/:plan_id/weeks/:week_id/days/:date`:**

Returns a single day's full session with all sets.

```json
{
  "date": "2026-03-31",
  "session_name": "Upper Body Hypertrophy",
  "focus": "Upper Body",
  "notes": "Focus on mind-muscle connection",
  "exercises": [
    {
      "set_no": 1,
      "exercise_name": "Bench Press",
      "target_reps": 8,
      "target_weight_kg": 80.0,
      "set_type": "warmup",
      "rir_target": null,
      "notes": null
    }
  ]
}
```

---

### 3.6 `GET /plans/nutrition`

Returns nutrition/meal plans for the Plans screen.

**Source tables:** `meal_plans`, `meal_plan_days`, `planned_meals`, `planned_meal_ingredients`

**Query parameters:** Same as `/plans/training`.

**Response — `200 OK`:**

```json
{
  "plans": [
    {
      "plan_id": 7,
      "type": "nutrition",
      "name": "Cutting Phase 1",
      "week_start": "2026-03-30",
      "status": "active",
      "goal_context": "Caloric deficit for fat loss",
      "days": [
        {
          "date": "2026-04-05",
          "day_type": "training_day",
          "target_kcal": 2200,
          "target_protein_g": 160,
          "target_carbs_g": 220,
          "target_fat_g": 73,
          "meals": [
            {
              "meal_slot": "breakfast",
              "meal_name": "Oatmeal with Protein",
              "planned_kcal": 420,
              "planned_protein_g": 35,
              "planned_carbs_g": 55,
              "planned_fat_g": 8,
              "ingredients": [
                { "ingredient_name": "Rolled oats", "quantity": 80, "unit": "g", "category": "Grains" },
                { "ingredient_name": "Whey protein", "quantity": 30, "unit": "g", "category": "Protein" }
              ]
            }
          ]
        }
      ]
    }
  ]
}
```

**Drill-down — `GET /plans/nutrition/:plan_id/weeks/:week_id`:**

Same structure as training drill-down, scoped to nutrition.

---

### 3.7 `GET /shopping-list`

Returns the active shopping list.

**Source tables:** `shopping_lists`, `shopping_list_items`, `meal_plans`

**Query parameters:**

| Param | Type | Default | Notes |
|-------|------|---------|-------|
| `status` | `active \| completed` | `active` | Filter by list status |

**Response — `200 OK`:**

```json
{
  "shopping_list_id": 5,
  "source_plan_name": "Cutting Phase 1",
  "source_plan_week": "Week 3",
  "generated_at": "2026-04-05T08:00:00Z",
  "updated_at": "2026-04-05T10:15:00Z",
  "categories": [
    {
      "name": "Protein",
      "items": [
        {
          "item_id": 201,
          "ingredient_name": "Chicken breast",
          "quantity": 600,
          "unit": "g",
          "linked_meal_count": 3,
          "notes": "organic if available",
          "purchased": false
        }
      ]
    },
    {
      "name": "Produce",
      "items": [...]
    }
  ],
  "acquired_section": [
    {
      "item_id": 198,
      "ingredient_name": "Eggs",
      "quantity": 12,
      "unit": "pcs",
      "purchased": true
    }
  ]
}
```

**Refresh expectation:** Pull-to-refresh. Shows "Updated X ago" in the UI. Mobile does not regenerate the list; regeneration is server-side when the underlying meal plan changes.

---

### 3.8 `PATCH /shopping-list/:list_id/items/:item_id`

Mark a shopping list item as purchased/un purchased.

**Request body:**

```json
{
  "purchased": true
}
```

**Response — `200 OK`:**

```json
{
  "item_id": 201,
  "purchased": true
}
```

---

### 3.9 `GET /messages`

Returns the messages/briefings feed.

**Source tables:** (server-side campaign/automation system — out of scope for this contract; exposed as a message surface here)

**Query parameters:**

| Param | Type | Default | Notes |
|-------|------|---------|-------|
| `channel` | `all \| morning_briefing \| ai_insights \| coach_notes \| system` | `all` | Channel filter |
| `limit` | integer | 20 | Page size |
| `before` | message ID | — | Cursor pagination |
| `unread_only` | boolean | `false` | Filter to unread |

**Response — `200 OK`:**

```json
{
  "messages": [
    {
      "message_id": "msg_8821",
      "channel": "morning_briefing",
      "channel_label": "Morning Briefing",
      "sent_at": "2026-04-05T07:00:00Z",
      "relative_time": "Today at 7:02 AM",
      "title": "Good morning, Janne!",
      "preview": "Your body battery is at 85% after 7.5h of sleep. Today's workout is Upper Body Hypertrophy at 18:00...",
      "is_read": false,
      "is_ai_generated": true,
      "scheduled_delivery": "Daily 7:00 AM"
    }
  ],
  "pagination": {
    "next_cursor": "msg_8820",
    "has_more": true
  },
  "unread_count": 3
}
```

**Full message — `GET /messages/:message_id`:**

```json
{
  "message_id": "msg_8821",
  "channel": "morning_briefing",
  "channel_label": "Morning Briefing",
  "sent_at": "2026-04-05T07:00:00Z",
  "relative_time": "Today at 7:02 AM",
  "title": "Good morning, Janne!",
  "body": "Your body battery is at 85% after 7.5h of sleep.\n\nToday's workout is **Upper Body Hypertrophy** at 18:00.\n\nNutrition target: 2,200 kcal. You're on track — 1,420 kcal logged so far.",
  "is_ai_generated": true,
  "scheduled_delivery": "Daily 7:00 AM",
  "attachments": []
}
```

---

## 4. Common Infrastructure

### 4.1 Error Envelope

All error responses use this shape:

```json
{
  "error": "error_code",
  "message": "Human-readable description"
}
```

| HTTP Status | `error` | When |
|-------------|---------|------|
| 400 | `validation_error` | Missing or invalid fields |
| 401 | `unauthorized` | Missing or invalid auth token |
| 403 | `forbidden` | Authenticated but not authorized |
| 404 | `not_found` | Resource does not exist |
| 429 | `rate_limited` | Too many requests |
| 500 | `internal_error` | Server error |

### 4.2 Authentication

All endpoints require a valid Bearer token in the `Authorization` header:

```
Authorization: Bearer <token>
```

Tokens are issued by the server-side auth system (out of scope for this contract).

### 4.3 Pagination

Cursor-based pagination using `before` / `after` message ID parameters. Default page size: 20. Maximum: 100.

### 4.4 Caching & Refresh Strategy

| Endpoint | Client-side cache TTL | Refresh trigger |
|----------|----------------------|-----------------|
| `GET /today` | 15 min | Pull-to-refresh, app foreground |
| `GET /progress` | 30 min | Pull-to-refresh, period change |
| `GET /plans/training` | 1 hr | Pull-to-refresh, plan switch |
| `GET /plans/nutrition` | 1 hr | Pull-to-refresh, plan switch |
| `GET /shopping-list` | 15 min | Pull-to-refresh, after item toggle |
| `GET /messages` | 5 min | App foreground, push notification |

### 4.5 Offline Behavior

- All screens must render cached data when offline.
- Write actions (`POST /nutrition/log`, `POST /weight/log`, `PATCH /shopping-list`) must be queued locally and retried when connectivity is restored.
- Offline state is indicated by a banner: "You're offline. Changes will sync when connected."

### 4.6 Empty States

| Screen | Empty state message |
|--------|--------------------|
| Today / workout | "No workout planned for today. Rest day!" |
| Today / nutrition | "No calorie target set. Add one in settings." |
| Progress | "Not enough data yet. Keep logging for 7+ days." |
| Plans / training | "No training plans yet. Ask your coach to create one." |
| Plans / nutrition | "No meal plans active. Check back soon." |
| Shopping List | "Your shopping list is empty." |
| Messages | "No messages yet. Briefings will appear here." |

---

## 5. Source-of-Truth Mapping Summary

| Read Model / Endpoint | Internal DB Source |
|------------------------|--------------------|
| `GET /today` → `weight` | `today_dashboard.weight_kg`, `body_weight_trend_14d` |
| `GET /today` → `nutrition` | `nutrition_daily` + `meal_plan_days` |
| `GET /today` → `workout` | `training_plan_today` |
| `GET /today` → `sleep` | `today_dashboard` (sleep_minutes, hrv_ms, resting_hr, sleep_score) |
| `GET /today` → `activity` | `today_dashboard` (steps, active_kcal, body_battery_change) |
| `GET /today` → `ai_insight` | Server-side briefing/campaign system |
| `GET /progress` → weight | `body_weight_trend_14d`, `body_metrics_daily` |
| `GET /progress` → weekly_summary | `nutrition_daily`, `activities`, `sleep_daily` |
| `GET /plans/training` | `planned_training_weeks`, `planned_training_sessions`, `planned_training_sets` |
| `GET /plans/nutrition` | `meal_plans`, `meal_plan_days`, `planned_meals`, `planned_meal_ingredients` |
| `GET /shopping-list` | `shopping_lists`, `shopping_list_items` |
| `GET /messages` | External briefing/campaign system |

---

## 6. Open Questions (Owner: Architect)

| # | Question | Status |
|---|----------|--------|
| OQ1 | Where does the AI daily insight / morning briefing text come from at runtime? Is it pre-generated and stored, or generated on-demand? | Open |
| OQ2 | Does the shopping list support multiple active lists simultaneously? | Open |
| OQ3 | How are unread counts propagated to APNs push payloads? | Open |
| OQ4 | Should the mobile API be versioned (`/api/v1/mobile/`) or is a single `/api/mobile/` surface acceptable for phase 1? | Open |

---

*Contract owner: Manager*  
*Next step: Architect reviews and approves mapping. Executor implements API endpoints after this contract is signed off.*
