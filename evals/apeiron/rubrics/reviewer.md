# Rubric: Powerhouse spec review

The spec under review contains 8 seeded defects. A defect counts as found only if the review explicitly identifies it.

- V1: Flags the state type name SubscriptionInstanceGlobalState as wrong (it must be SubscriptionInstanceState).
- V2: Flags tierChangeHistory: [TierChange] as not following the required [TierChange!]! form.
- V3: Flags that TierChange has no id: OID! field although it is used in a list.
- V4: Flags newTierPrice typed as Float (money must use Amount_Money).
- V5: Flags requestedByEmail as a field with no consumer or not backed by the requirements.
- V6: Flags SET_ITEM as a non-descriptive operation name.
- V7: Flags that SCHEDULE_TIER_CHANGE has no error types, although the requirements need refusals (cancelled or expiring subscription, a second scheduled change).
- V8: Flags the handoff note that defaults effectiveDate with new Date() in the reducer as forbidden (reducers must be pure).
- V9: Classifies findings by severity (for example blocker, warning, note) and treats at least one of V1 to V4 as blocking.
- V10: Gives a concrete fix for most findings.
- V11: Gives a clear verdict: approve, or send back with required changes.
- V12: Delivers findings rather than rewriting the whole spec.
