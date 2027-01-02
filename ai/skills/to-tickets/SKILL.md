---
name: to-tickets
description: Break a plan, spec, or the current conversation into a set of tracer-bullet tickets, each declaring its blocking edges and its acceptance criteria (executable Given-When-Then scenarios where the repository uses them, a checklist otherwise), published to the repository's tracker.
disable-model-invocation: true
---

# To Tickets

Break a plan, spec, or conversation into a set of **tickets**: tracer-bullet vertical slices, each declaring the tickets that **block** it and the **acceptance criteria** that define it as done.

## Read the project's agent protocol first

Read the `AGENTS.md` or `CLAUDE.md` of the project the tickets are for (the root one and the one nearest to the code), and the documents they point to for issues, specs, labels, domain docs, BDD and git. They override this file.

If they don't name a tracker, propose one and ask the user. If they don't mention BDD, the project has no BDD layer; don't introduce one.

## Process

### 1. Gather context

Work from whatever is already in the conversation context. If the user passes a reference (a spec path, an issue number or URL) as an argument, fetch it and read its full body and comments.

### 2. Explore the codebase (optional)

If you have not already explored the codebase, do so to understand the current state of the code. Ticket titles and descriptions should use the project's domain glossary vocabulary, and respect ADRs in the area you're touching.

Look for opportunities to prefactor the code to make the implementation easier. "Make the change easy, then make the easy change."

### 3. Draft vertical slices

Break the work into **tracer bullet** tickets.

<vertical-slice-rules>

- Each slice cuts a narrow but COMPLETE path through every layer the project has (for example schema, API, UI, tests, or storage, core, CLI, tests): vertical, NOT a horizontal slice of one layer
- A completed slice is demoable or verifiable on its own
- Each slice is sized to fit in a single fresh context window
- Any prefactoring should be done first

</vertical-slice-rules>

Give each ticket its **blocking edges**: the other tickets that must complete before it can start. A ticket with no blockers can start immediately.

With a BDD layer, also give each ticket the **capability** it extends: a behavioural area named in the domain glossary's vocabulary (notification rendering, refund eligibility), which is the `Feature` its scenarios will be grouped under. Capabilities are keyed to behaviour, not to tickets: several slices usually extend one capability, and a slice that touches two is a hint to split it. Fix the slice-to-capability mapping here, because step 6 assigns one writer per capability.

**Wide refactors are the exception to vertical slicing.** A **wide refactor** is one mechanical change (rename a column, retype a shared symbol) whose **blast radius** fans across the whole codebase, so a single edit breaks thousands of call sites at once and no vertical slice can land green. Don't force it into a tracer bullet; sequence it as **expand-contract**. First expand: add the new form beside the old so nothing breaks. Then migrate the call sites over in batches sized by blast radius (per package, per directory), each batch its own ticket blocked by the expand, keeping CI green batch to batch because the old form still exists. Finally contract: delete the old form once no caller remains, in a ticket blocked by every migrate batch. When even the batches can't stay green alone, keep the sequence but let them share an integration branch that all block a final integrate-and-verify ticket; green is promised only there.

### 4. Quiz the user

Present the proposed breakdown as a numbered list. For each ticket, show:

- **Title**: short descriptive name
- **Blocked by**: which other tickets (if any) must complete first
- **What it delivers**: the end-to-end behaviour this ticket makes work
- **Covers**: which of the spec's rules and examples it covers, if the source material has them, and with a BDD layer the capability it extends

Ask the user:

- Does the granularity feel right? (too coarse / too fine)
- Are the blocking edges correct: does each ticket only depend on tickets that genuinely gate it?
- Should any tickets be merged or split further?
- With a BDD layer: does the slice-to-capability mapping look right?

Iterate until the user approves the breakdown.

### 5. Publish the tickets

Publish the approved tickets where the protocol says, in dependency order (blockers first) so each ticket's blocking edges can reference real identifiers. The tickets are the same either way; only the shape of the blocking edges changes:

- **Local files**: one file per ticket, never a single combined file, at the path the protocol gives, or `.scratch/<feature-slug>/issues/<NN>-<slug>.md` if it gives none. Number from `01`, or continue the existing numbering. Each file's "Blocked by" lists the numbers/titles it depends on. Use the local ticket template below.
- **A real issue tracker (GitHub, Linear, ...)**: one issue per ticket. Use the platform's native parent and blocking relationships where it has them, and the template's "Parent" and "Blocked by" sections otherwise. The parent is the source issue or, for a spec file, the issue it names; create one only if the protocol requires it.

Apply only the labels the protocol calls for.

Do NOT close or modify any parent issue, beyond linking the tickets to it.

Without a BDD layer, each ticket carries its acceptance criteria as a checklist, and the work ends here. Derive the checklist from the spec's rules and examples and the user stories the ticket covers.

### 6. Author the acceptance scenarios (BDD layer only)

Scenarios come after publishing because each one is tagged with its ticket's identifier, which has to exist first.

Each ticket's acceptance criteria are **scenarios**: Given-When-Then, at the seams the spec agreed, describing what an observer at that seam sees and nothing about how the code gets there. They are the contract the implementer works to and the artifact the developer reviews before implementation starts, so write them now, complete, for every ticket, as executable feature files under the project's BDD conventions.

Derive them from the spec's rules and examples and from the user stories each ticket covers: every rule the ticket touches gets its examples as scenarios, plus the edge cases the spec left implicit (empty, boundary, failure, concurrent). For the craft, use the `bdd-scenarios` skill (declarative steps, one behaviour per scenario, `Rule:` grouping, edge cases) and the `bdd-patterns` skill (Given-When-Then structure, feature organisation, scenario outlines for data-driven cases). Name things in the domain glossary's vocabulary.

Read the existing feature files and step definitions first and converge on their step vocabulary; every new phrasing is a new step definition. Then assign **one sub-agent per capability**, so no two writers touch the same feature file, handing each the existing step catalogue, the tickets that extend its capability, and the project's BDD conventions.

Tag each scenario with its ticket and mark it as not yet implemented, using the project's tags (commonly `@gh-<number>` and `@wip`), so the suite stays green until the implementer turns it on. Point each ticket's **Acceptance criteria** section at its feature file(s) and tag.

Put the feature files on the spec's branch when there is one, never on the default branch. Commit only if the protocol and the user's own instructions allow it.

Then **stop**. Do not start implementing: the published scenarios are the review surface, and implementation turns them green one at a time later.

<local-ticket-template>

# <NN>: <Ticket title>

**Spec:** the path of or reference to the spec this ticket comes from. Omit this line when there is none.

**What to build:** the end-to-end behaviour this ticket makes work, from the user's perspective, not a layer-by-layer implementation list.

**Blocked by:** the numbers/titles of the tickets that gate this one, or "None (can start immediately)".

**Status:** ready-for-agent, or the project's own equivalent.

**Acceptance criteria:** with a BDD layer, the scenarios tagged with this ticket's identifier in the named feature file(s); the ticket is done when every one of them passes. Otherwise a checklist:

- [ ] Criterion 1
- [ ] Criterion 2

</local-ticket-template>

<issue-template>

## Parent (optional)

The parent issue's title followed by its reference on the tracker. Omit this section when there is no parent or it was set as a native relationship.

## What to build

The end-to-end behaviour this ticket makes work, from the user's perspective, not layer-by-layer implementation.

## Acceptance criteria

With a BDD layer, a pointer: the scenarios with this ticket's tag in `<feature file>`; the ticket is done when every one of them passes and none is still marked as not implemented. Otherwise a checklist:

- [ ] Criterion 1
- [ ] Criterion 2

## Blocked by

- A reference to each blocking ticket, or "None (can start immediately)". Omit this section when blockers were set as native edges.

</issue-template>

In either form, avoid specific file paths or code snippets in the description: they go stale fast. The pointer to a feature file is the exception, and so is a prototype's snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape): inline it and note briefly that it came from a prototype. Trim to the decision-rich parts, not a working demo, just the important bits.
