import { Router, Request, Response } from 'express';
import { z } from 'zod';
import { getTrainingSessions, createTrainingSession } from '../db/queries/training.js';

const router = Router();

const CreateTrainingSessionSchema = z.object({
  date: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
  startTime: z.string().optional(),
  endTime: z.string().optional(),
  sessionName: z.string().optional(),
  notes: z.string().optional(),
  source: z.string().optional(),
  type: z.string().optional(),
  durationMin: z.number().int().min(0).optional(),
  kcalBurned: z.number().int().min(0).optional(),
});

function getUserId(_req: Request): string {
  return process.env.DEFAULT_USER_ID ?? '00000000-0000-0000-0000-000000000001';
}

// GET /api/training/sessions
router.get('/sessions', async (req: Request, res: Response) => {
  try {
    const userId = getUserId(req);
    const { startDate, endDate } = req.query;
    const sessions = await getTrainingSessions(
      userId,
      typeof startDate === 'string' ? startDate : undefined,
      typeof endDate === 'string' ? endDate : undefined
    );
    res.json({ data: sessions, count: sessions.length });
  } catch (err) {
    console.error('[training] GET /sessions error', err);
    res.status(500).json({ error: 'Failed to fetch training sessions' });
  }
});

// POST /api/training/sessions
router.post('/sessions', async (req: Request, res: Response) => {
  try {
    const parsed = CreateTrainingSessionSchema.safeParse(req.body);
    if (!parsed.success) {
      res.status(400).json({ error: 'Invalid request body', details: parsed.error.flatten() });
      return;
    }
    const userId = getUserId(req);
    const session = await createTrainingSession({
      userId,
      ...parsed.data,
    });
    res.status(201).json({ data: session });
  } catch (err) {
    console.error('[training] POST /sessions error', err);
    res.status(500).json({ error: 'Failed to create training session' });
  }
});

export default router;
