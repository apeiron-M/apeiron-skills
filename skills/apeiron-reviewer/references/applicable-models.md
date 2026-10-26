# Applicable Document Models

Central registry of all document models in this repo, their schemas, editors, and subgraph locations.

**This file is a snapshot and goes stale.** The registry of record is `document-models/*/` in the current repo (schemas in `v<N>/schema.graphql`): list it first, and update this file when they differ.

**Maintained by:** `apeiron-reviewer` (updated when models are added/removed)
**Referenced by:** `apeiron-architect`, `apeiron-developer`, `apeiron-coordinator`

| Model | Schema | Editor | Subgraph |
|-------|--------|--------|----------|
| service-offering | `document-models/service-offering/schema.graphql` | `editors/service-offering-editor/` | `subgraphs/resources-services/` |
| subscription-instance | `document-models/subscription-instance/schema.graphql` | `editors/subscription-instance-editor/` | — |
| resource-template | `document-models/resource-template/schema.graphql` | `editors/resource-template-editor/` | `subgraphs/resources-services/` |
| resource-instance | `document-models/resource-instance/schema.graphql` | `editors/resource-instance-editor/` | — |
| work-breakdown | `document-models/work-breakdown/schema.graphql` | — | — |
| multisig-participation-agreement | `document-models/multisig-participation-agreement/schema.graphql` | `editors/multisig-participation-agreement-editor/` | — |
| facet | `document-models/facet/schema.graphql` | — | — |

## When to Update

- After adding a new document model
- After creating/removing an editor for a model
- After adding/removing a subgraph for a model
- During `apeiron-reviewer` schema audit
