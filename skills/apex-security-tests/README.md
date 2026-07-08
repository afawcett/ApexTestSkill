# Apex Security-Aware Tests

Agent skill for writing and reviewing Apex test classes that respect user security via `System.runAs` and permission set assignment.

**Agent entry point:** [SKILL.md](SKILL.md) — operational rules and patterns. This README is for authors and migration context; agents should treat API 67 behaviour as a given and follow SKILL.md.

## Why this skill exists

Production Apex can enforce CRUD, FLS, and sharing for the **running user** — either explicitly (`with sharing`, `WITH USER_MODE`, `Security.stripInaccessible`) or by default from API 67.0 onward. Tests must exercise code under the same constraints real users hit, using a **Standard User** plus the **least-privilege permission set** that matches each scenario.

The skill assumes permission sets for the functionality under test already exist in project metadata (`force-app/main/default/permissionsets/`).

## Historical context: pre–API 67 vs API 67+

Understanding this shift explains why older test suites break after an API bump — and why missing `runAs` was misleading, not harmless.

### Before Summer '26 / API 67.0

Tests ran in the context of the user executing the test suite. Without `System.runAs`, Apex in test methods ran in **system mode**: CRUD, FLS, and sharing were not enforced. Tests could pass even when production users would be denied access. That made suites against securely written code **misleading** — they did not reflect end-user experience.

### From API 67.0 onward

Tests run in **user mode**. Classes compiled at API 67+ enforce CRUD, FLS, and sharing on SOQL and DML by default. `@TestSetup` and test methods without `System.runAs` and the correct permission set may fail with `Insufficient permissions` or inaccessible fields. That is **expected**, not a platform bug.

### Summer '26 / API 67.0 — secure by default

From API version 67.0 onward (even when production code has no explicit security keywords):

- Database operations default to **user mode** (CRUD, FLS, sharing enforced).
- Undeclared classes default to **`with sharing`**.
- Bypass requires explicit opt-in (`without sharing`, `WITH SYSTEM_MODE`, `AccessLevel.SYSTEM_MODE`, etc.).

Defaults apply per class based on its **compiled API version**. Classes on API 66 or earlier keep system-mode defaults until bumped to 67.

**Implications for tests:**

- At API 67+, plain SOQL and DML respect the `runAs` user's permissions, including in `@TestSetup`.
- Do not expect `WITH USER_MODE` or `with sharing` in source unless the class is on an older API — the default already enforces user mode.
- Older code using explicit user-mode patterns still needs the same `runAs` + permission set approach.
- **Exception:** Apex triggers always run in system mode. Test trigger logic separately from user-context service/controller code.

### Migrating test suites to API 67

| Symptom after bump | Likely cause | Fix |
|--------------------|--------------|-----|
| `@TestSetup` FLS/CRUD failure | Setup without `runAs` and correct permission set | Add persona + permission set; seed inside `runAs` |
| `Insufficient permissions` on query | Wrong permission set or missing `runAs` | Map scenario to least-privilege set |
| Test passed before bump, fails now | Previously ran in system mode | Add `runAs` — the old pass was not validating real access |
| Fewer query rows | Sharing/ownership | Fix owner or runAs user, not production code |

## Design principles

1. **Least privilege** — One permission set per scenario; never default every test to the highest-privilege set.
2. **Persona fidelity** — Seed `@TestSetup` data as the user who would create it in production.
3. **Negative boundaries** — At least one test per permission boundary where the wrong persona is denied.
4. **Confirm before writing** — Summarise user-mode scope, objects/fields, persona mapping, and setup plan; get approval unless told to proceed.

## File layout

```
apex-security-tests/
├── SKILL.md              # Agent instructions (start here for agents)
├── README.md             # Context and rationale for authors
├── reference/
│   ├── discovering-permission-sets.md
│   ├── user-factory.md
│   ├── test-setup-patterns.md
│   ├── test-methods.md
│   └── negative-tests.md
└── examples/
    └── quote-app.md      # Illustrative domain (not a universal checklist)
```
