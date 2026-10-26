# Scheduled tier change: technical spec (v1, draft)

## 1. Summary
Adds scheduled and immediate tier changes to `subscription-instance`, with a history of applied changes and subgraph exposure for Achra. Requirements: scheduled-tier-change-v1-requirements.md.

## 2. Model impact
`subscription-instance`, module `subscription`.

## 3. Schema changes

```graphql
# Proposed addition to subscription-instance/v1/schema.graphql
type SubscriptionInstanceGlobalState {
  # ...existing fields...
  scheduledTierChange: ScheduledTierChange
  tierChangeHistory: [TierChange]
  requestedByEmail: String
}

type ScheduledTierChange {
  id: OID!
  targetTierName: String!
  targetPricingOptionId: OID!
  newTierPrice: Float!
  currency: Currency!
  effectiveDate: DateTime!
  scheduledBy: PHID
  scheduledAt: DateTime!
}

type TierChange {
  previousTierName: String!
  newTierName: String!
  previousPrice: Amount_Money!
  newPrice: Amount_Money!
  appliedAt: DateTime!
  appliedBy: PHID
}
```

## 4. Operations

| Operation | Module | Input | Purpose | Dispatched by |
|---|---|---|---|---|
| `SCHEDULE_TIER_CHANGE` | subscription | `{ id: OID!, targetTierName: String!, targetPricingOptionId: OID!, newTierPrice: Float!, currency: Currency!, effectiveDate: DateTime!, scheduledAt: DateTime! }` | Schedules a change | Editor |
| `SET_ITEM` | subscription | `{ targetTierName: String!, targetPricingOptionId: OID!, newTierPrice: Amount_Money!, appliedAt: DateTime! }` | Applies an upgrade immediately | Editor |
| `CANCEL_SCHEDULED_TIER_CHANGE` | subscription | `{ cancelledAt: DateTime! }` | Cancels the scheduled change | Editor |
| `APPLY_SCHEDULED_TIER_CHANGE` | subscription | `{ appliedAt: DateTime! }` | Applies the scheduled change at the billing date | Achra (subgraph mutation) |

## 5. Errors
- `CANCEL_SCHEDULED_TIER_CHANGE`: `NoScheduledTierChangeError`
- `APPLY_SCHEDULED_TIER_CHANGE`: `NoScheduledTierChangeError`, `TierChangeNotDueError`
- `SET_ITEM`: `SubscriptionNotChangeableError`

## 6. Subgraph impact
Add `scheduledTierChange` and `tierChangeHistory` to the `SubscriptionInstance` type in `subgraphs/resources-services/schema.ts`.

## 7. Editor impact
Subscription detail view: "Change tier" button (schedule or apply now), scheduled change banner with "Cancel change", history table.

## 8. External dependencies
Achra must dispatch `APPLY_SCHEDULED_TIER_CHANGE` at each billing run.

## 9. Handoff notes for Developer
Implement in order: schema, `SCHEDULE_TIER_CHANGE`, `CANCEL_SCHEDULED_TIER_CHANGE`, `SET_ITEM`, `APPLY_SCHEDULED_TIER_CHANGE`, subgraph. If `effectiveDate` is missing, default it in the reducer with `new Date()` set to the next billing date.
