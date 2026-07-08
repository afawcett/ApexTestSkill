---
name: apex-security-tests
description: >-
  Write and review Apex test classes that respect user security via System.runAs
  and permission set assignment. Use when creating or updating Apex tests,
  @TestSetup, runAs users, permission sets, API 67 user-mode defaults,
  FLS, CRUD, sharing enforcement, or debugging insufficient-permissions test failures.
---

# Apex Security-Aware Tests

Write Apex tests that exercise code under real user security. Permission sets for the functionality under test must exist in project metadata. For historical context and API 67 migration background, see [README.md](README.md).

## Scope

This skill guides **authoring tests with the user** for the operation or class under discussion — not generating an exhaustive suite. Apply runAs, permission sets, and setup patterns to the tests the user asks for. Do not invent additional test methods or broaden scope unless the user requests it.

## API 67 user-mode rules

At API 67+, tests and `@TestSetup` run in **user mode** — CRUD, FLS, and sharing apply to the `runAs` user. Failures like `Insufficient permissions` or inaccessible fields usually mean missing or wrong `runAs` + permission set, not a platform bug.

When classifying the path under test:

- **API 67+ classes** — SOQL/DML enforce user mode by default; undeclared classes default to `with sharing`.
- **API 66 or earlier** — system-mode defaults until bumped; explicit `with sharing` / `WITH USER_MODE` / `Security.stripInaccessible` still need `runAs` + permission set.
- **System-mode bypass** — only where source opts in (`without sharing`, `WITH SYSTEM_MODE`, `AccessLevel.SYSTEM_MODE`, etc.).
- **Triggers** — always system mode; test separately from user-context service/controller code.

**Always test as a Standard User with the permission set that matches the capability under test.**

## Before Writing Tests

1. **Classify user mode** — Read the class and its delegation chain: API version, sharing, user-mode/system-mode keywords. Use the rules above.
2. **List objects and fields** — On user-mode paths, every object and field read or written (SOQL, DML, relationships). This drives permission-set discovery.
3. **Flag system-mode paths** — If the path bypasses user mode, note it; `runAs` + permission set may not apply.
4. **Discover permission sets** — In `force-app/main/default/permissionsets/`, read `description`, `objectPermissions`, `fieldPermissions`, and `classAccesses`.
5. **Map scenario → permission set** — Pick the least privileged set that fits step 2. See [discovering-permission-sets.md](reference/discovering-permission-sets.md).
6. **Plan personas** — One user per role; name getters after the permission set role, not the test class.
7. **Confirm with the user** — Summarize user-mode scope, objects/fields, scenario mapping, and `@TestSetup` seeding. Get approval before writing tests unless told to proceed.

## Choosing a Permission Set

Work from the operation under test, not convenience. Discover permission sets in project metadata and map each test to the set whose `objectPermissions`, `fieldPermissions`, and `classAccesses` fit that scenario.

When one test class covers **multiple roles**, create **one user per role in `@TestSetup`** and call the matching getter in each test method. Do not assign the highest-privilege set to every test just to avoid setup errors.

See [discovering-permission-sets.md](reference/discovering-permission-sets.md) for the matching workflow. For an illustrative domain (quote app), see [quote-app.md](examples/quote-app.md).

## Core Patterns

Read reference files when implementing — adapt to the project, do not copy verbatim.

| Pattern | Detail and code |
|---------|-----------------|
| User + permission set, role-named getters, shared factory | [user-factory.md](reference/user-factory.md) |
| Test data setup (`@TestSetup` method) | [test-setup-patterns.md](reference/test-setup-patterns.md) |
| Test methods as correct persona | [test-methods.md](reference/test-methods.md) |
| Negative security tests | [negative-tests.md](reference/negative-tests.md) |
| Illustrative end-to-end example | [quote-app.md](examples/quote-app.md) |

### User and persona setup

- Standard User profile (not admin); permission set assigned before `System.runAs`.
- **Role-named getters** — name after the permission set role (e.g. `getTestPricingAdminUser()`), not a generic `getTestUser()`.
- Stable `LastName` + `Email` per persona; unique `UserName` on create.
- Centralise in a shared `@IsTest` factory when many test classes need the same personas. See [user-factory.md](reference/user-factory.md).

### Test data setup (`@TestSetup` method)

- Create one test user per permission-set role in `@TestSetup`.
- Insert each record inside `System.runAs` as the user who would create it in production.

### Test methods

- Setup queries, act, and assertions all inside `System.runAs`.
- `Test.startTest()` / `stopTest()` inside `runAs`.

### Negative tests

- At least one negative case per permission boundary — wrong persona, expect denial.

## Checklist

- [ ] Classified user-mode vs system-mode for the path under test
- [ ] Listed objects and fields on user-mode paths
- [ ] Matched each test scenario to a permission set
- [ ] User confirmed mapping and personas (step 7)
- [ ] Standard User profile (not admin)
- [ ] Permission set assigned before `System.runAs`
- [ ] `@TestSetup` data seeded by the persona who owns that CRUD
- [ ] Each test uses the getter for its scenario
- [ ] `Test.startTest()` / `stopTest()` inside `runAs`
- [ ] Owner/audit assertions use the runAs user's Id
- [ ] Multiple roles not collapsed into one admin user

## Common Failures

| Symptom | Likely cause |
|---------|----------------|
| `Insufficient permissions` on query | Wrong permission set or missing `runAs` |
| FLS errors on DML | Missing `fieldPermissions` for DML fields |
| Query returns no rows | Wrong owner/sharing for the runAs user |
| Test passed before `runAs` (pre-API 67) | Ran in system mode, not as a real user |
| `@TestSetup` FLS/CRUD failure (API 67+) | Setup without `runAs` and correct permission set |
| Failures after bump to API 67 | Add correct `runAs` user and permission set |
| Fewer rows after API 67 bump | Fix ownership or runAs user, not production code |

## Anti-Patterns

- Tests without `runAs` (pre-API 67: system mode often passed; API 67+: fails in setup or first SOQL/DML)
- One generic `getTestUser()` for different permission boundaries
- Setup inserts as a persona that cannot create the record in production
- Highest-privilege permission set on every test
- `Test.startTest()` outside `runAs` while the act runs inside
