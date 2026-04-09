import { query } from '../index.js';

export interface NutritionEntry { [key: string]: unknown; id: string; user_id: string; date: string; meal_time: string; meal_slot: string | null; description: string; kcal: number; protein_g: number | null; carbs_g: number | null; fat_g: number | null; fiber_g: number | null; source: string; entry_method: string; confidence: string | null; created_at: string; }

export interface NutritionLog {
  date: string;
  meal_time: string;
  meal_slot: string | null;
  description: string;
  kcal: number;
  protein_g: number | null;
  carbs_g: number | null;
  fat_g: number | null;
  fiber_g: number | null;
  source: string;
}

export async function getNutritionLogs(userId: string, startDate?: string, endDate?: string): Promise<NutritionEntry[]> {
  const params: unknown[] = [userId];
  let where = 'WHERE user_id = $1';

  if (startDate) {
    params.push(startDate);
    where += ` AND date >= $${params.length}`;
  }
  if (endDate) {
    params.push(endDate);
    where += ` AND date <= $${params.length}`;
  }

  return query<NutritionEntry>(
    `SELECT id, user_id, date, meal_time, meal_slot, description, kcal,
            protein_g, carbs_g, fat_g, fiber_g, source, entry_method,
            confidence, created_at
     FROM nutrition_entries
     ${where}
     ORDER BY meal_time DESC`,
    params
  );
}

export interface CreateNutritionEntryInput {
  userId: string;
  date: string;
  mealTime: string;
  mealSlot?: string;
  description: string;
  kcal: number;
  proteinG?: number;
  carbsG?: number;
  fatG?: number;
  fiberG?: number;
  source?: string;
  entryMethod?: string;
  confidence?: string;
}

export async function createNutritionEntry(input: CreateNutritionEntryInput): Promise<NutritionEntry> {
  const rows = await query<NutritionEntry>(
    `INSERT INTO nutrition_entries
       (user_id, date, meal_time, meal_slot, description, kcal,
        protein_g, carbs_g, fat_g, fiber_g, source, entry_method, confidence, created_at)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, now())
     RETURNING id, user_id, date, meal_time, meal_slot, description, kcal,
               protein_g, carbs_g, fat_g, fiber_g, source, entry_method,
               confidence, created_at`,
    [
      input.userId,
      input.date,
      input.mealTime,
      input.mealSlot ?? null,
      input.description,
      input.kcal,
      input.proteinG ?? null,
      input.carbsG ?? null,
      input.fatG ?? null,
      input.fiberG ?? null,
      input.source ?? 'ios-app',
      input.entryMethod ?? 'manual',
      input.confidence ?? null,
    ]
  );
  return rows[0];
}
