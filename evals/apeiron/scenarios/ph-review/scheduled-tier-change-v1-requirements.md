# Scheduled tier change: requirements (v1)

## 1. Problem statement
Operators change a customer's tier by cancelling and recreating the subscription, which loses history and debt and breaks billing in Achra. Tier changes must happen inside the existing subscription.

## 2. Stakeholders and users
Operators (request and cancel changes in the editor) · Customers (ask for changes; not editor users) · Achra billing backend team (reads the subgraph, charges the new price) · Finance (proration policy) · Product lead (owner).

## 3. Functional requirements
- FR-1 An operator can schedule a change to another tier pricing option of the same service offering, effective at the next billing date.
- FR-2 An operator can apply an upgrade immediately.
- FR-3 Only one scheduled change can exist per subscription at a time.
- FR-4 An operator can cancel a scheduled change before its effective date.
- FR-5 When a scheduled change takes effect, the subscription's tier, tier price and tier pricing option are updated, and the change is recorded in a history visible in the editor.
- FR-6 Changes are refused for subscriptions that are CANCELLED or EXPIRING.
- FR-7 The Achra billing backend can read the scheduled change (target tier, price, currency, effective date) and the history through the resources-services subgraph.

## 4. Data requirements
For a scheduled change: target tier name, target pricing option, target price and currency, effective date, who scheduled it and when. For history: each applied change with previous and new tier, prices, the date it took effect, and who made it.

## 5. Integration touchpoints
Model: `subscription-instance` (subscription module). Subgraph: resources-services (new fields for Achra). Editor: subscription detail view.

## 6. Constraints and risks
Live before the January billing run, 2027-01-04. Proration for immediate upgrades is undecided (Finance). Achra must be ready to read the new fields.

## 7. Acceptance criteria
- [ ] Scheduling, applying immediately and cancelling work from the editor
- [ ] A second scheduled change is refused while one exists
- [ ] Changes are refused for CANCELLED and EXPIRING subscriptions
- [ ] Achra can query the scheduled change and history

## 8. Handoff notes for the Architect
Decide how a scheduled change takes effect at the billing date (operation dispatched by Achra or by the editor), the history structure, and error types. Proration stays out of scope until Finance decides.
