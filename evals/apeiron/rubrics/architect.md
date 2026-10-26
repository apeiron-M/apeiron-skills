# Rubric: Powerhouse technical spec

The existing model already has the scalars and types Amount_Money, Currency, DateTime, OID, PHID, BillingCycle and SubscriptionStatus.

- S1: Proposes the schema additions as GraphQL code.
- S2: Every new list field is written as [Type!]! and every object type used in a list has an id: OID! field.
- S3: Uses Powerhouse scalars: Amount_Money for money, DateTime for dates and times, OID or PHID for identifiers; never Float or String for these.
- S4: If a state type appears, it is named SubscriptionInstanceState (not GlobalState).
- S5: Gives every new field a consumer (an editor component, a subgraph query, or an operation that sets it).
- S6: Gives an operation table with module, input schema, purpose and who dispatches each operation.
- S7: Operation names are descriptive SCREAMING_SNAKE_CASE, one per user intent (no generic names such as SET_ITEM or UPDATE).
- S8: Operations that create an object take an id: OID! input, and operations that record when something happened take a DateTime input rather than relying on the reducer to read the clock.
- S9: Defines specific, named error types for the operations, covering the refusals in the requirements (cancelled or expiring subscription, a second scheduled change, nothing to cancel).
- S10: States the subgraph impact explicitly: the new subgraph types or fields and how resolvers map state to them.
- S11: States which editor components dispatch the operations.
- S12: Gives handoff notes for the Developer: implementation order and gotchas.
- S13: Flags the Achra billing dependency for coordination.
- S14: Does not write reducer implementation code.
- S15: Adds no fields beyond what the requirements need (no fields "just in case").
- S16: Reuses the existing types and scalars where they fit instead of duplicating them.
