import { Router, Request, Response } from 'express';
import { z } from 'zod';
import { getNutritionLogs, createNutritionEntry } from '../db/queries/nutrition.js';

const router = Router();

const CreateNutritionEntrySchema = z.object({
  date: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
  mealTime: z.string(),
  mealSlot: z.string().optional(),
  description: z.string().min(1),
  kcal: z.number().int().min(0),
  proteinG: z.number().min(0).optional(),
  carbsG: z.number().min(0).optional(),
  fatG: z.number().min(0).optional(),
  fiberG: z.number().min(0).optional(),
});

function getUserId(_req: Request): string {
  // Single-user personal deployment: use env var or default user
  return process.env.DEFAULT_USER_ID ?? '00000000-0000-0000-0000-000000000001';
}

// GET /api/nutrition/logs
router.get('/logs', async (req: Request, res: Response) => {
  try {
    const userId = getUserId(req);
    const { startDate, endDate } = req.query;
    const logs = await getNutritionLogs(
      userId,
      typeof startDate === 'string' ? startDate : undefined,
      typeof endDate === 'string' ? endDate : undefined
    );
    res.json({ data: logs, count: logs.length });
  } catch (err) {
    console.error('[nutrition] GET /logs error', err);
    res.status(500).json({ error: 'Failed to fetch nutrition logs' });
  }
});

// POST /api/nutrition/logs
router.post('/logs', async (req: Request, res: Response) => {
  try {
    const parsed = CreateNutritionEntrySchema.safeParse(req.body);
    if (!parsed.success) {
      res.status(400).json({ error: 'Invalid request body', details: parsed.error.flatten() });
      return;
    }
    const userId = getUserId(req);
    const entry = await createNutritionEntry({
      userId,
      ...parsed.data,
    });
    res.status(201).json({ data: entry });
  } catch (err) {
    console.error('[nutrition] POST /logs error', err);
    res.status(500).json({ error: 'Failed to create nutrition entry' });
  }
});

export default router;
