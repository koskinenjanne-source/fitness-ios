import { query } from '../index.js';

export interface TrainingSession {
  id: string;
  date: string;
  start_time: string | null;
  type: string | null;
  duration_min: number | null;
  kcal_burned: number | null;
  source: string | null;
  estimated: boolean | null;
  created_at: string;
}

export interface StrengthSession { [key: string]: unknown; id: string; user_id: string; date: string; start_time: string | null; end_time: string | null; linked_activity_id: string | null; session_name: string | null; notes: string | null; source: string; created_at: string; }

export interface TrainingSessionResponse { [key: string]: unknown; id: string; date: string; start_time: string | null; end_time: string | null; type: string | null; duration_min: number | null; kcal_burned: number | null; source: string; estimated: boolean | null; session_name: string | null; notes: string | null; }

export async function getTrainingSessions(userId: string, startDate?: string, endDate?: string): Promise<TrainingSessionResponse[]> {
  const params: unknown[] = [userId];
  let where = 'WHERE ss.user_id = $1';

  if (startDate) {
    params.push(startDate);
    where += ` AND ss.date >= $${params.length}`;
  }
  if (endDate) {
    params.push(endDate);
    where += ` AND ss.date <= $${params.length}`;
  }

  // Return combined view of strength sessions + legacy training sessions
  return query<TrainingSessionResponse>(
    `SELECT
       ss.id::text,
       ss.date,
       ss.start_time,
       ss.end_time,
       COALESCE(ts.type, 'strength') as type,
       ts.duration_min,
       ts.kcal_burned,
       ss.source,
       ts.estimated,
       ss.session_name,
       ss.notes
     FROM strength_sessions ss
     LEFT JOIN training_sessions ts ON ts.id = ss.linked_activity_id::integer
     ${where}
     ORDER BY ss.date DESC, ss.start_time DESC`,
    params
  );
}

export interface CreateTrainingSessionInput {
  userId: string;
  date: string;
  startTime?: string;
  endTime?: string;
  sessionName?: string;
  notes?: string;
  source?: string;
  type?: string;
  durationMin?: number;
  kcalBurned?: number;
}

export async function createTrainingSession(input: CreateTrainingSessionInput): Promise<StrengthSession> {
  const rows = await query<StrengthSession>(
    `INSERT INTO strength_sessions
       (user_id, date, start_time, end_time, session_name, notes, source, created_at)
     VALUES ($1, $2, $3, $4, $5, $6, $7, now())
     RETURNING id::text, user_id, date, start_time, end_time, linked_activity_id::text,
               session_name, notes, source, created_at`,
    [
      input.userId,
      input.date,
      input.startTime ?? null,
      input.endTime ?? null,
      input.sessionName ?? null,
      input.notes ?? null,
      input.source ?? 'ios-app',
    ]
  );
  return rows[0];
}
