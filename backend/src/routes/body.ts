import { Router, Request, Response } from 'express';
import { z } from 'zod';
import { getBodyLogs, createBodyLog } from '../db/queries/body.js';

const router = Router();

const CreateBodyLogSchema = z.object({
  date: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
  measuredAt: z.string().optional(),
  weightKg: z.number().min(0).optional(),
  fatPct: z.number().min(0).max(100).optional(),
  fatKg: z.number().min(0).optional(),
  muscleKg: z.number().min(0).optional(),
  waterPct: z.number().min(0).optional(),
  boneKg: z.number().min(0).optional(),
  bmi: z.number().min(0).optional(),
  bmrKcal: z.number().int().min(0).optional(),
  visceralFatIndex: z.number().optional(),
  source: z.string().optional(),
});

function getUserId(_req: Request): string {
  return process.env.DEFAULT_USER_ID ?? '00000000-0000-0000-0000-000000000001';
}

// GET /api/body/logs
router.get('/logs', async (req: Request, res: Response) => {
  try {
    const userId = getUserId(req);
    const days = req.query.days ? parseInt(String(req.query.days), 10) : 30;
    const logs = await getBodyLogs(userId, days);
    res.json({ data: logs, count: logs.length });
  } catch (err) {
    console.error('[body] GET /logs error', err);
    res.status(500).json({ error: 'Failed to fetch body logs' });
  }
});

// POST /api/body/logs
router.post('/logs', async (req: Request, res: Response) => {
  try {
    const parsed = CreateBodyLogSchema.safeParse(req.body);
    if (!parsed.success) {
      res.status(400).json({ error: 'Invalid request body', details: parsed.error.flatten() });
      return;
    }
    const userId = getUserId(req);
    const log = await createBodyLog({
      userId,
      ...parsed.data,
    });
    res.status(201).json({ data: log });
  } catch (err) {
    console.error('[body] POST /logs error', err);
    res.status(500).json({ error: 'Failed to create body log' });
  }
});

export default router;
