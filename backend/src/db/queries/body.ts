import { query } from '../index.js';

export interface BodyMeasurement { [key: string]: unknown; id: string; user_id: string; date: string; measured_at: string; weight_kg: number | null; fat_pct: number | null; fat_kg: number | null; muscle_kg: number | null; water_pct: number | null; bone_kg: number | null; bmi: number | null; bmr_kcal: number | null; visceral_fat_index: number | null; source: string | null; created_at: string; }

export interface BodyLogEntry { [key: string]: unknown; date: string; measured_at: string | null; weight_kg: number | null; fat_pct: number | null; fat_kg: number | null; muscle_kg: number | null; water_pct: number | null; bone_kg: number | null; bmi: number | null; bmr_kcal: number | null; visceral_fat_index: number | null; source: string | null; }

export async function getBodyLogs(userId: string, days = 30): Promise<BodyLogEntry[]> {
  return query<BodyLogEntry>(
    `SELECT
       bm.local_date as date,
       bm.measured_at,
       bm.weight_kg,
       bm.fat_pct,
       bm.fat_kg,
       bm.muscle_kg,
       bm.water_pct,
       bm.bone_kg,
       bm.bmi,
       bm.bmr_kcal,
       bm.visceral_fat_index,
       bm.source
     FROM body_measurements bm
     WHERE bm.user_id = $1
       AND bm.local_date >= CURRENT_DATE - INTERVAL '1 day' * $2::integer
     ORDER BY bm.local_date DESC`,
    [userId, days]
  );
}

export interface CreateBodyLogInput {
  userId: string;
  date: string;
  measuredAt?: string;
  weightKg?: number;
  fatPct?: number;
  fatKg?: number;
  muscleKg?: number;
  waterPct?: number;
  boneKg?: number;
  bmi?: number;
  bmrKcal?: number;
  visceralFatIndex?: number;
  source?: string;
}

export async function createBodyLog(input: CreateBodyLogInput): Promise<BodyMeasurement> {
  const measuredAt = input.measuredAt ?? new Date().toISOString();
  const rows = await query<BodyMeasurement>(
    `INSERT INTO body_measurements
       (user_id, local_date, measured_at, weight_kg, fat_pct, fat_kg, muscle_kg,
        water_pct, bone_kg, bmi, bmr_kcal, visceral_fat_index, source, created_at)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, now())
     RETURNING id::text, user_id, local_date as date, measured_at, weight_kg,
               fat_pct, fat_kg, muscle_kg, water_pct, bone_kg, bmi, bmr_kcal,
               visceral_fat_index, source, created_at`,
    [
      input.userId,
      input.date,
      measuredAt,
      input.weightKg ?? null,
      input.fatPct ?? null,
      input.fatKg ?? null,
      input.muscleKg ?? null,
      input.waterPct ?? null,
      input.boneKg ?? null,
      input.bmi ?? null,
      input.bmrKcal ?? null,
      input.visceralFatIndex ?? null,
      input.source ?? 'ios-app',
    ]
  );
  return rows[0];
}
