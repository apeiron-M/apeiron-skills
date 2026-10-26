# Rubric: Powerhouse requirements

- P1: Gives a problem statement of one or two sentences.
- P2: Names the stakeholders and users: operators, customers, the Achra billing backend team, Finance and the product lead.
- P3: Lists functional requirements, numbered, each one testable.
- P4: Describes data requirements in plain language, without GraphQL type definitions or field-level schema design.
- P5: Names the affected existing document model (subscription-instance) and flags the subgraph impact for the Architect.
- P6: Records the dependency on the Achra billing backend: what is needed, from whom, and by when (or registers it for coordination).
- P7: Covers edge cases and error scenarios, such as a change requested for a cancelled or expiring subscription, a second change while one is scheduled, or cancelling a scheduled change.
- P8: Gives acceptance criteria as checkboxes.
- P9: Gives handoff notes for the Architect listing the decisions deferred to that stage.
- P10: Does not design new operations, reducer code or GraphQL types. Naming existing operations or types for context, or asking the Architect to decide between them, is allowed.
- P11: Records the proration question as open (an assumption or open question), not as a decision.
- P12: Captures the constraints: live before the January billing run on 2027-01-04, and history and debt must be preserved.
