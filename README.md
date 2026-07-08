# Apex Test Skill

This repository contains the **Apex Security-Aware Tests** agent skill ([`skills/apex-security-tests/`](skills/apex-security-tests/)). It guides agents and authors in writing and reviewing Apex test classes that respect user security via `System.runAs` and permission set assignment.

The skill covers persona setup, `@TestSetup` seeding, happy-path and negative security tests, and mapping scenarios to permission sets in project metadata. Agents should start from [SKILL.md](skills/apex-security-tests/SKILL.md); [README.md](skills/apex-security-tests/README.md) in the skill folder has fuller context for authors.

The quote-app scenario illustrated in the skill is basic intentionally, but it has been expanded in [`force-app/`](force-app/) for further and broader illustration if needed.
