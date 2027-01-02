# Glossary Format

## Structure

```md
# {Context Name}

{One or two sentence description of what this context is and why it exists.}

## Language

**Order**:
{A one or two sentence description of the term}
_Avoid_: Purchase, transaction

**Invoice**:
A request for payment for an **Order**, sent to its **Customer** after delivery.
_Avoid_: Bill, payment request

**Customer**:
A person or organization that places an **Order**.
_Avoid_: Client, buyer, account
```

## Rules

- **Be opinionated.** When multiple words exist for the same concept, pick the best one and list the others under `_Avoid_`.
- **Keep definitions tight.** One or two sentences max. Define what it IS, not what it does.
- **Bold other glossary terms inside a definition.** When a definition mentions another term, write it as `**Order**`, and let the sentence around it say how the two relate.
- **Only include terms specific to this project's context.** General programming concepts (timeouts, error types, utility patterns) don't belong even if the project uses them extensively. Before adding a term, ask: is this a concept unique to this context, or a general programming concept? Only the former belongs.
- **Group terms under subheadings** when natural clusters emerge. If all terms belong to a single cohesive area, a flat list is fine.

## Single vs multi-context repos

**Single context (most repos):** One `docs/glossary.md` at the repo root.

**Multiple contexts:** Each context has its own `docs/glossary.md`. The root `docs/glossary.md` also lists the contexts, where their glossaries live, and how they relate to each other. Its `## Language` section holds only the terms all contexts share; omit it when there are none:

```md
# {System Name}

{One or two sentence description of the system as a whole.}

## Contexts

- [Ordering](../src/ordering/docs/glossary.md): receives and tracks customer orders
- [Billing](../src/billing/docs/glossary.md): generates invoices and processes payments
- [Fulfillment](../src/fulfillment/docs/glossary.md): manages warehouse picking and shipping

## Relationships

- **Ordering → Fulfillment**: Ordering emits `OrderPlaced` events; Fulfillment consumes them to start picking
- **Fulfillment → Billing**: Fulfillment emits `ShipmentDispatched` events; Billing consumes them to generate invoices
- **Ordering ↔ Billing**: Shared types for `CustomerId` and `Money`

## Language

**Money**:
An amount together with its currency.
_Avoid_: Price, amount
```

The skill infers which structure applies:

- If the root `docs/glossary.md` has a `## Contexts` section, multiple contexts: read it and the glossaries it lists that are relevant to the topic
- If it has no such section, single context
- If there is no root `docs/glossary.md`, create it lazily when the first term is resolved

When multiple contexts exist, infer which one the current topic relates to. If unclear, ask. Put a new term in that context's glossary, and in the root one only when every context uses it with the same meaning. When a second context appears in a single-context repo, add the `## Contexts` section to the root `docs/glossary.md` and move the terms that belong to one context into its own glossary.
