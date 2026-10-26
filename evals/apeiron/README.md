# Apeiron eval lab

Autoresearch-style tests for the five Apeiron skills on the Powerhouse stack. Loop and rules: `program.md`. History: `results.tsv`.

**Scenarios:** the real `subscription-instance` schema (v1) with an invented feature, scheduled tier changes: stakeholder notes for the analyst, agreed requirements for the architect, a spec with 8 seeded Powerhouse defects for the reviewer, an approved spec for the developer (text only, no repo), and a dependency register for the coordinator.
**Rubrics:** the powervetra conventions (state type naming, `[T!]!` with `id: OID!`, Powerhouse scalars, pure reducers, named errors) and the Apeiron rule that every field traces to a consumer.
**Judge:** a separate model, majority of three votes per check. **Control:** the same task without the skill.

## Results

| Stage | Without the skill | First version | Final | Output words |
|---|---|---|---|---|
| Business analyst | 0.33 | 1.00 | **0.92** | 2,994 → 3,062 |
| Architect | 0.50 | 0.88 | **0.94** | 2,779 → 2,961 |
| Reviewer | 1.00 | 0.96 | **1.00** | 1,923 → 2,102 |
| Developer | 0.70 | 0.90 | **0.90** | 1,430 → 1,362 |
| Coordinator | 1.00 | 0.94 | **0.89** | 1,786 → 1,063 |

## Experiments

| Experiment | Result |
|---|---|
| Health fixes: skills read as files (no Skill tool here), versioned schema paths, missing folders and skills handled, vault from `~/.claude/CLAUDE.md`, model registry defers to the repo, descriptions about 70 percent shorter | Kept: required, neutral within noise |
| Reviewer: convention breaks that fail codegen are blockers | Kept: 0.96 → 1.00 |
| Developer: implement exactly the spec, hand gaps back as questions | Kept: 0.85 → 0.90 |
| Coordinator: reply under about 900 words | Kept: one check lower, 43 percent shorter |
| Architect: "trace and verify, never invent" principle | **Rejected**: score dropped; the model kept guessing scalars |
| Architect: copy each scalar from an existing field of the same kind | Kept: 0.88 → 0.94, scalar check fixed |

## Open items

- S15 (no fields beyond the requirements) fails for every architect variant, with and without the skill. Next step: a field-to-requirement table in the spec format.
- One scenario per stage and two runs per variant: treat differences of one check as noise.
- The developer stage is tested on text output only; the two-step MCP and source rule and the tsc and lint gate are not executed here.
