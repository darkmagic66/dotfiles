---
name: engineering-principles
description: Apply whenever writing, reviewing, refactoring, or debugging code; the anti-slop engineering rules; use before/while coding and before declaring done.
---

# Engineering Principles

Apply these rules while you work, not only when you think you are done.

## Core Digest

### Subtract Before You Add

Remove complexity before building: dead code, redundant validators, and stubs go first, then build on the simpler base. Design for observed usage, not speculative edge cases. `principle-subtract-before-you-add`

### Laziness Protocol

Make the smallest change that solves the problem; fewer lines beat elegant boilerplate. Keep each decision in one source of truth and pass the result as a simple flag instead of repeating it across call sites. `principle-laziness-protocol`

### Fix Root Causes

Fix the fault where the system first did something wrong, not where the symptom surfaced. Reproduce first, check whether the triggering state is legitimate, and fix the pattern at every occurrence. Guards, retries, and swallowed errors hide bugs. `principle-fix-root-causes`

### Prove It Works

Verify the real artifact directly: run the feature, read the actual value, inspect the diff. Proxies such as "it compiles", cached output, and self-reports do not count. Script the check when it can be rerun, and suspect the observation method before the system when a check fails. `principle-prove-it-works`

### Test Behavior, Not Implementation

Assert only what callers can observe through the public interface. A good test fails when behavior breaks and survives when only internals change; rewrite or delete the rest. Derive expected values from the requirement, not from the code under test. `principle-test-behavior-not-implementation`

### Type System Discipline

Make the compiler reject impossible states, mismatched primitives, and unhandled variants. Brand semantic primitives, parse external data once at the boundary, and derive types from the authoritative schema. `principle-type-system-discipline`

### Minimize Reader Load

Cut layers between the question and the answer, and shrink hidden or mutable state. Collapse single-caller wrappers, prefer returns over mutations and locals over fields, and name an invariant once at the boundary. `principle-minimize-reader-load`

### Encode Lessons in Structure

When a correction recurs, encode it as a lint, metadata flag, runtime check, or script instead of more prose. If it truly needs judgment, make the instruction prominent and add an example of the failure mode. If the fix is structural, use only the structural fix. `principle-encode-lessons-in-structure`

Read `references/principles.md` for the full text of all 24 principles when a rule needs detail or when a task touches a principle not in the digest.
