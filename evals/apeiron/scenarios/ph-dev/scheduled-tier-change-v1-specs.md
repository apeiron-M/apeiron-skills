# Scheduled tier change: technical spec (v1, approved)

## Schema (already applied)

```graphql
type ScheduledTierChange {
  id: OID!
  targetTierName: String!
  targetPricingOptionId: OID!
  targetPrice: Amount_Money!
  currency: Currency!
  effectiveDate: DateTime!
  scheduledBy: PHID
  scheduledAt: DateTime!
}
# on SubscriptionInstanceState:
#   scheduledTierChange: ScheduledTierChange
#   lastTierChangeCancelledAt: DateTime
```

## Operation to implement now

| Operation | Module | Input | Purpose | Dispatched by |
|---|---|---|---|---|
| `CANCEL_SCHEDULED_TIER_CHANGE` | subscription | `{ cancelledAt: DateTime!, reason: String }` | Removes the scheduled change before it takes effect and records when it was cancelled | Editor, "Cancel change" button |

Errors: `NoScheduledTierChangeError` (nothing scheduled), `TierChangeAlreadyEffectiveError` (`cancelledAt` is on or after `effectiveDate`).

Behaviour: set `scheduledTierChange` to null and `lastTierChangeCancelledAt` to `cancelledAt`. `reason` is optional and not stored in state in v1.

Existing reducer file: `document-models/subscription-instance/v1/src/reducers/subscription.ts`.
