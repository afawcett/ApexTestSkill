# Discovering Permission Sets

Map each test scenario to the **least-privilege** permission set in project metadata.

## Where to look

In `force-app/main/default/permissionsets/`, read each file's:

- `description` — intended role or capability
- `objectPermissions` — CRUD per object
- `fieldPermissions` — read/edit per field
- `classAccesses` — Apex classes granted to the persona

## How to match

Work from the **operation under test**, not convenience:

1. List every object and field on the user-mode path (SOQL, DML, relationships).
2. Find the set whose grants cover that path with the fewest extra privileges.
3. If the entry point is a specific controller or service, confirm `classAccesses` includes it.
4. When multiple roles appear in one test class, assign **one user per role** — do not reuse the highest-privilege set for every test.

For an illustrative mapping table (quote app), see [quote-app.md](../examples/quote-app.md).
