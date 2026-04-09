import { query } from '../index.js';

export interface ShoppingList {
  [key: string]: unknown;
  id: string;
  user_id: string;
  meal_plan_id: string | null;
  week_start: string;
  status: string;
  created_at: string;
}

export interface ShoppingListItem {
  [key: string]: unknown;
  id: string;
  shopping_list_id: string;
  ingredient_name: string;
  quantity: number | null;
  unit: string | null;
  category: string | null;
  linked_meal_count: number;
  purchased: boolean;
  notes: string | null;
}

export interface MealPlan {
  [key: string]: unknown;
  name: string | null;
  week_number: number | null;
}

export interface ShoppingListWithItems {
  shopping_list_id: string;
  source_plan_name: string | null;
  source_plan_week: string | null;
  generated_at: string;
  updated_at: string;
  categories: Array<{
    name: string;
    items: ShoppingListItem[];
  }>;
  acquired_items: ShoppingListItem[];
}

export async function getActiveShoppingList(userId: string): Promise<ShoppingListWithItems | null> {
  // Get active shopping list for user
  const lists = await query<ShoppingList>(
    `SELECT id::text, user_id::text, meal_plan_id::text, week_start::text, status, created_at::text
     FROM shopping_lists
     WHERE user_id = $1 AND status = 'active'
     ORDER BY created_at DESC
     LIMIT 1`,
    [userId]
  );

  if (lists.length === 0) {
    return null;
  }

  const list = lists[0];
  const listId: string = list.id as string;
  const mealPlanId: string | null = list.meal_plan_id as string | null;

  // Get source meal plan name if linked
  let sourcePlanName: string | null = null;
  let sourcePlanWeek: string | null = null;

  if (mealPlanId !== null) {
    const plans = await query<MealPlan>(
      `SELECT name, week_number FROM meal_plans WHERE id = $1`,
      [mealPlanId]
    );
    if (plans.length > 0) {
      sourcePlanName = plans[0].name as string | null;
      const wk = plans[0].week_number as number | null;
      if (wk !== null) {
        sourcePlanWeek = `Week ${wk}`;
      }
    }
  }

  // Get all items
  const items = await query<ShoppingListItem>(
    `SELECT id::text, shopping_list_id::text, ingredient_name, quantity, unit, category,
            linked_meal_count, purchased, notes
     FROM shopping_list_items
     WHERE shopping_list_id = $1
     ORDER BY category ASC NULLS LAST, ingredient_name ASC`,
    [listId]
  );

  // Group by category
  const categoryMap = new Map<string, ShoppingListItem[]>();
  const acquired: ShoppingListItem[] = [];

  for (const item of items) {
    if (item.purchased) {
      acquired.push(item);
    } else {
      const cat = (item.category as string | null) ?? 'Other';
      if (!categoryMap.has(cat)) {
        categoryMap.set(cat, []);
      }
      categoryMap.get(cat)!.push(item);
    }
  }

  const categories = Array.from(categoryMap.entries()).map(([name, items]) => ({
    name,
    items,
  }));

  // Sort categories in a sensible order
  const categoryOrder = ['Protein', 'Dairy', 'Produce', 'Grains', 'Pantry', 'Other'];
  categories.sort((a, b) => {
    const ai = categoryOrder.indexOf(a.name);
    const bi = categoryOrder.indexOf(b.name);
    return (ai === -1 ? 99 : ai) - (bi === -1 ? 99 : bi);
  });

  return {
    shopping_list_id: listId,
    source_plan_name: sourcePlanName,
    source_plan_week: sourcePlanWeek,
    generated_at: list.created_at as string,
    updated_at: list.created_at as string,
    categories,
    acquired_items: acquired,
  };
}

export async function updateItemPurchased(
  itemId: string,
  purchased: boolean
): Promise<{ item_id: string; purchased: boolean } | null> {
  const result = await query<{ item_id: string; purchased: boolean }>(
    `UPDATE shopping_list_items
     SET purchased = $2
     WHERE id = $1
     RETURNING id::text as item_id, purchased`,
    [itemId, purchased]
  );
  if (result.length === 0) return null;
  return { item_id: result[0].item_id, purchased: result[0].purchased };
}
