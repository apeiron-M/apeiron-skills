# Stakeholder input: tier changes for subscriptions

From: the product lead, notes from the operator sync on 2026-12-01

- Operators keep getting requests from customers to move to a bigger or smaller tier.
- Today the operator cancels the subscription and creates a new one. The history and the open debt line items are lost, and the customer gets a new subscription ID, which confuses the Achra billing backend.
- Customers want the change to apply from their next billing date. For upgrades, some customers want it immediately.
- Achra billing (backend, owned by the billing team) must charge the new tier price from the right cycle. They read subscriptions through the resources-services subgraph today.
- Finance asked what happens to proration when a change is immediate. Nobody has decided.
- Lena wants this live before the January billing run on 2027-01-04.
- Operators should be able to cancel a scheduled change before it takes effect.

The existing model is `subscription-instance` (schema in `document-models/subscription-instance/v1/schema.graphql`).
