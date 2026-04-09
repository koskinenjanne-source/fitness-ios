import { Router, Request, Response } from 'express';
import { z } from 'zod';
import { getActiveShoppingList, updateItemPurchased } from '../db/queries/shopping.js';

const router = Router();

function getUserId(_req: Request): string {
  return process.env.DEFAULT_USER_ID ?? '00000000-0000-0000-0000-000000000001';
}

// GET /api/shopping-list
router.get('/', async (req: Request, res: Response) => {
  try {
    const userId = getUserId(req);
    const data = await getActiveShoppingList(userId);

    if (!data) {
      res.status(200).json({
        shopping_list_id: null,
        source_plan_name: null,
        source_plan_week: null,
        generated_at: null,
        updated_at: null,
        categories: [],
        acquired_items: [],
      });
      return;
    }

    res.json(data);
  } catch (err) {
    console.error('[shopping] GET / error', err);
    res.status(500).json({ error: 'internal_error', message: 'Failed to fetch shopping list' });
  }
});

// PATCH /api/shopping-list/:listId/items/:itemId
const PatchItemSchema = z.object({
  purchased: z.boolean(),
});

router.patch('/:listId/items/:itemId', async (req: Request, res: Response) => {
  try {
    const parsed = PatchItemSchema.safeParse(req.body);
    if (!parsed.success) {
      res.status(400).json({ error: 'validation_error', message: 'purchased must be a boolean' });
      return;
    }

    const result = await updateItemPurchased(req.params.itemId, parsed.data.purchased);

    if (!result) {
      res.status(404).json({ error: 'not_found', message: 'Shopping list item not found' });
      return;
    }

    res.json(result);
  } catch (err) {
    console.error('[shopping] PATCH /:listId/items/:itemId error', err);
    res.status(500).json({ error: 'internal_error', message: 'Failed to update item' });
  }
});

export default router;
