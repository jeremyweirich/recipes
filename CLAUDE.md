# Project notes for Claude

Shared meal-planning + grocery web app for Jeremy (Android) and his wife (iPhone). Must work well in mobile Safari and Chrome; installable to home screen (PWA). No native apps.

## Plan
- Recipes live in `recipes/*.md` (YAML front matter + markdown body). Format is documented in README.md; `scripts/build-recipes.mjs` validates and emits `dist/recipes.json`.
- `sections.json` = store sections in walking order, ingredient → section map, pantry staples.
- App (`app/`): weekly swipe deck of recipe cards → picked recipes add ingredients to a shared grocery list grouped by store section; either person can add/remove/check items. Static site on GitHub Pages; shared state in Supabase (realtime, no login). Should tolerate poor in-store signal (offline, sync later).
- Combine ingredients by `item`: weights merge (oz/lb), volumes merge (tsp/tbsp/cup), counts merge by unit. Weight and count of the same item stay side by side ("onion: 1 + ½ lb").
- Repo is public: never commit secrets. The Supabase publishable key is fine in client code; there is no login, so it can read and edit the shared tables (by choice).

## Measurements (standing rule: apply quietly)
- US kitchen units only: cups/tbsp/tsp for volume, lb (oz only under ¼ lb) for weight, counts (`whole`, `clove`, `can`, `bunch`…) for things bought by the piece. Prefer counts when that's how it's bought (2 medium turnips, not ⅔ lb).
- Inches not cm, °F not °C, including in notes and method text. Nutrition ("9 g net carbs") stays in grams.
- When adding or editing recipes, convert any metric amounts silently with kitchen-friendly fractions (¼ ⅓ ½ ⅔ ¾). Don't ask about it or call it out unless a conversion is genuinely ambiguous.
- Backstop in code: `app/js/units.js` converts metric to US in the recipe build, in items typed into the app, and in list rows already saved.
- One ingredient name per thing you'd buy: use `mushrooms` (variety in `note`), not separate names per variety, so the list merges.

## Conventions
- New recipes get a `photo_prompt:` describing the finished dish as it looks on the plate (colors, texture, garnish), not its ingredient list. Ingredient-list prompts gave bean/corn soups for chili verde and carrots for carnitas.
- Run `npm run check` after editing recipes or sections.json.
- Keep ingredient `item` names consistent across recipes; add new ones to sections.json.
- Keep MVP small: swipe, shared list by section, manual add, check-off and remove. Later: servings scaling, "both swiped yes" mode, photo upload.

## App layout
- `app/index.html`, `app/app.css`: one page, three tabs (Plan, Extras, List), `<dialog>` sheets.
- Recipe `kind`: `meal` (default, swipe deck) or `side`/`dessert`/`bundle` (Extras tab, add/remove toggle). Extras reuse `picks` (one row per slug), so no schema change; bundles need no servings and skip photo generation.
- `app/js/store.js`: Supabase data + localStorage outbox (optimistic; ops replayed on fresh server state; 4xx ops dropped). Realtime triggers a full refetch.
- `app/js/combine.js`: pure merging/formatting/section-guessing; `app/js/units.js`: US unit conversion (both unit tested in `test/combine.test.mjs`).
- `scripts/generate-photos.mjs`: Pollinations placeholders, run in the deploy workflow; regenerates when a recipe's `photo_prompt` changes (tracked in `recipes/photos/generated/prompts.json`).
- `app/sw.js`: shell cached per build (`__BUILD__` stamped by `scripts/build-site.mjs`); Supabase never cached.
- `supabase/migrations/`: schema. No login: `anon` can read and write the shared tables. New tables need explicit grants + RLS policies for `anon`.
- After UI changes: `npm run build && PLAYWRIGHT=<path> node test/e2e.mjs` and look at `test/shots/`.
