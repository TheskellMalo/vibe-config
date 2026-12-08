# Occasion-based shopping lists

Reference for `grocery-shopping`. Categories for the multi-select (`ask_user_question`, `multiSelect: true`): produce, proteins, snacks, drinks, dairy/alternatives, pantry staples, household.

## Quick top-up

Ask: categories running low (multi-select) + how many people.
Suggested default per category:
- Produce: bananas, apples, mixed greens, onions, garlic, lemons
- Proteins: eggs, chicken breast, ground beef or tofu
- Snacks: chips/crackers, nuts, granola bars
- Drinks: sparkling water, coffee or tea
- Dairy/alternatives: milk or oat milk, butter, cheese, yogurt
- Pantry staples: olive oil, rice, pasta, canned tomatoes, cereal
- Household: paper towels, dish soap, trash bags, toilet paper

## Weekly refresh

Fuller list: everything above plus fresh vegetables for 3–4 meals, fruit variety, bread, a dessert, and any staples flagged low.

## Specific meals

Ask which meals; build the ingredient list automatically from the recipes (list each ingredient with quantity). Example: "pasta night + stir-fry + tacos" → pasta, sauce, ground beef, bell peppers, rice, soy sauce, tortillas, cheese, salsa, lettuce.

## Special event

Ask: what event + how many guests. Scale quantities (rule of thumb: 1.5× the per-person estimate for drinks/snacks). Suggest: appetizers, main, sides, drinks, dessert, plus ice and napkins/plates if household stock is unknown.

## Sick day stock-up

Ask: how many people + categories needed (multi-select). Standard list: soup (canned or fresh ingredients), tea with honey, bananas, toast/bread, crackers, ginger ale or electrolyte drinks, tissues, any medication-adjacent items the user names themselves (see guardrail: no health details persisted, no medication names in web searches).

## Rules

- Generate the list from the user's answers this session — never from cross-session memory; ask preferences via `ask_user_question` at the start.
- Apply known dietary restrictions silently; flag conflicts and suggest alternatives automatically.
- Present the full list for confirmation via `ask_user_question` before opening the store app.
- Never substitute an item without asking (2–3 alternatives via `ask_user_question`).
