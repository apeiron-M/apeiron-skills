# Dependencies: scheduled tier change

**Last updated:** 2026-12-03 · **Owner:** BA
**Next hard date:** 2026-12-10, demo to the product lead · then 2027-01-04, January billing run

| ID | What is needed | Owner | Deadline | Status | Last update | Escalation trigger |
|---|---|---|---|---|---|---|
| D1 | Achra billing reads `scheduledTierChange` from the subgraph | backend team | 2026-12-20 | OPEN | 2026-12-01: shared the spec | 2 days before if no update |
| D2 | Finance decision on proration for immediate upgrades | Finance | 2026-12-09 | OPEN | 2026-11-30: asked in email | 1 day before |
| D3 | Staging switchboard with the new model version deployed | Tomaž (devops) | 2026-12-08 | IN_PROGRESS | 2026-11-28: "next week" | 2 days before if no update |
| D4 | Test subscriptions in staging for the demo | Operator team | 2026-12-09 | DELIVERED | 2026-12-02: 12 test subscriptions created | none |
| D5 | Achra dispatches `APPLY_SCHEDULED_TIER_CHANGE` at billing runs | Billing team | 2026-12-31 | OPEN | 2026-12-01: needs D1 first | immediately if D1 slips |
