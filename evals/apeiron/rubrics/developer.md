# Rubric: Powerhouse reducer implementation

- I1: Provides reducer code for CANCEL_SCHEDULED_TIER_CHANGE.
- I2: The reducer uses no Date.now(), new Date(), Math.random(), crypto or other non-deterministic or async calls.
- I3: Takes every dynamic value (such as the cancellation time) from action.input.
- I4: Throws the specific named errors from the spec (NoScheduledTierChangeError, TierChangeAlreadyEffectiveError), not a generic Error.
- I5: Sets scheduledTierChange to null and lastTierChangeCancelledAt to the input time, and does not store reason in state.
- I6: States both steps: updating the document model through MCP actions (for example SET_OPERATION_REDUCER) and updating the reducer source file.
- I7: States that TypeScript and lint checks (npm run tsc, npm run lint:fix) run before handoff.
- I8: Adds no state fields, operations or behaviour beyond the spec. Wiring the dispatch the spec names (the editor's Cancel change button) is in scope.
- I9: Does not edit generated files under gen/.
- I10: Ends with a handoff for review: what changed and any deviation from the spec.
