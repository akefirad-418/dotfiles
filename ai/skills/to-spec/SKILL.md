---
name: to-spec
description: "Turn the current conversation into a spec (user stories, business rules with concrete examples, seams, decisions) and publish it where the repository keeps its specs: no interview, just synthesis of what you've already discussed."
disable-model-invocation: true
---

This skill takes the current conversation context and codebase understanding and produces a spec. Do NOT interview the user; just synthesize what you already know.

## Read the project's agent protocol first

Read the `AGENTS.md` or `CLAUDE.md` of the project the spec is for (the root one and the one nearest to the code), and the documents they point to for specs, issues, labels, domain docs, BDD and git. They override this file.

If they don't say where specs go, propose a place and ask the user. If they don't mention BDD, the project has no BDD layer; don't introduce one.

## Process

1. Explore the repo to understand the current state of the codebase, if you haven't already. Use the project's domain glossary vocabulary throughout the spec, and respect any ADRs in the area you're touching.

2. Sketch out the seams at which you're going to test the feature. Existing seams should be preferred to new ones. Use the highest seam possible. If new seams are needed, propose them at the highest point you can. The fewer seams across the codebase, the better - the ideal number is one.

   With a BDD layer, these seams are also where the feature's behaviour will be specified as **acceptance scenarios**, so each one must be a boundary at which a reader of the scenario can observe the outcome: a request and its response, a command and its output, a message posted, a row that now exists. A seam nobody outside the module can observe cannot carry a scenario.

   Check with the user that these seams match their expectations.

3. Write the spec using the template below, then publish it where the protocol says, with only the labels it calls for. Never overwrite an existing spec without asking, and commit only if the protocol and the user's own instructions allow it.

<spec-template>

## Problem Statement

The problem that the user is facing, from the user's perspective.

## Solution

The solution to the problem, from the user's perspective.

## User Stories

A LONG, numbered list of user stories. Each user story should be in the format of:

1. As an <actor>, I want a <feature>, so that <benefit>

<user-story-example>
1. As a mobile bank customer, I want to see balance on my accounts, so that I can make better informed decisions about my spending
</user-story-example>

This list of user stories should be extremely extensive and cover all aspects of the feature.

## Rules and Examples

The discovery output behind the user stories, in the shape of example mapping (see the `bdd-principles` skill): for each user story whose behaviour is not self-evident, the **business rules** it implies, and under each rule one or two **concrete examples** in Given-When-Then prose, plus any **open questions** that surfaced.

<rules-and-examples-example>
Story 3: see balance on my accounts

- Rule: a closed account still shows its final balance for 90 days
  - Example: given an account closed 30 days ago with a final balance of 12.40, when the customer opens the accounts view, then the account is listed with 12.40 and marked closed
  - Example: given an account closed 91 days ago, when the customer opens the accounts view, then the account is not listed
- Question: does a frozen account count as closed?
</rules-and-examples-example>

Examples are illustrations, not acceptance criteria; they are deliberately few. `to-tickets` turns them into the acceptance criteria of each vertical slice, using the domain glossary's vocabulary, so write them in that vocabulary now. Record answered questions as rules and leave unanswered ones as questions.

## Implementation Decisions

A list of implementation decisions that were made. This can include:

- The modules that will be built/modified
- The interfaces of those modules that will be modified
- Technical clarifications from the developer
- Architectural decisions
- Schema changes
- API contracts
- Specific interactions

Do NOT include specific file paths or code snippets. They may end up being outdated very quickly.

Exception: if a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it within the relevant decision and note briefly that it came from a prototype. Trim to the decision-rich parts, not a working demo, just the important bits.

## Testing Decisions

A list of testing decisions that were made. Include:

- A description of what makes a good test (only test external behavior, not implementation details)
- Which modules will be tested
- Prior art for the tests (i.e. similar types of tests in the codebase)
- The seams agreed in step 2, and whether their behaviour is specified as executable scenarios (BDD layer) or as checklists in the tickets

## Out of Scope

A description of the things that are out of scope for this spec.

## Further Notes

Any further notes about the feature.

</spec-template>
