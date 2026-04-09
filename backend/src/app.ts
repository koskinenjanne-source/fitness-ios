import express from 'express';
import cors from 'cors';
import { nutritionRouter, trainingRouter, bodyRouter, shoppingRouter } from './routes/index.js';

const app = express();

app.use(cors());
app.use(express.json());

// Health check
app.get('/health', (_req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// Mount route modules
app.use('/api/nutrition', nutritionRouter);
app.use('/api/training', trainingRouter);
app.use('/api/body', bodyRouter);
app.use('/api/shopping-list', shoppingRouter);

// 404 handler
app.use((_req, res) => {
  res.status(404).json({ error: 'Not found' });
});

export default app;
