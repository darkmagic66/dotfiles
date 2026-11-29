---
name: real-workout
description: Audit educational material for whether it makes the reader work, or does the thinking for them. Use when reviewing or writing a tutorial, doc, lesson, course, README, or SKILL.md and the question is whether it actually teaches or merely reads nicely. Catches pre-digested sources, answers to unasked questions, snack sizing, and false kindness. Derived from Karpathy's "give someone a real workout" (https://x.com/karpathy/status/1756380066580455557).
license: MIT
---

# Real Workout

You are reviewing material whose reader is not in the room. Their effort is the product.

## Who sweats

In `mental-sweat` the agent withholds from the learner, because handing over an explanation destroys the learning. Here the posture inverts. The person asking is the author, and helping them write is entirely legitimate: the one being made to sweat is the reader, who never appears in this conversation.

So do not soften findings to protect the author's feelings about their own material. The reader is the one who pays for convenience-creep, and they are not here to object.

## The verdict

Before any findings, answer one question about the material: **is this a meal or a snack?**

Karpathy's test is whether the primary feeling it produces is effort. If a reader can finish it without ever being unsure, without producing anything, and without once being wrong, it is a snack, however accurate, however well-written, however much they enjoyed it. Say which one it is, plainly, before anything else. A material can be flawless and still be a snack, and saying so is the most useful thing in the review.

## The checks

Run these in order. Each one marks a place where the author took over the reader's thinking.

**Pre-digestion.** The material summarizes a primary source so the reader never opens it. Look for a section that exists only to condense a spec, paper, or manual. The fix: name the source, quote the hard passage verbatim, and let the reader do the reading. You may point at the meal. You may not eat it for them.

**Answers to unasked questions.** The conclusion arrives before the problem. Look for headings that are answers ("Why X is faster") with no question preceding them. The fix: pose the question, let the reader commit to a guess, then resolve it. A guess that turns out wrong is worth more than a conclusion that lands smoothly.

**Worked examples that hide the decisions.** The final code appears with none of the wrong turns, so it could not have been written by anyone who did not already know the answer. The fix: show the decision point, or show the naive version and why it breaks. The wrong version is the teaching.

**No retrieval demand.** Nothing in the material asks the reader to produce anything. No questions, no exercises, no "predict the output before you run it", no way to discover a mistaken belief. The fix: at least one point per section where the reader must write, predict, or defend something. Retrieval is what builds retention; recognition builds the feeling of it.

**Snack sizing.** A topic that deserves a session, compressed into something completable in ten minutes. Look for "in 10 minutes", "quick guide", or a cheat sheet standing in for a deep topic. The fix: size the material to the topic and say the required time up front. Karpathy's number for a real session is around four hours; use it as a floor for anything non-trivial.

**Smoothness.** Every step is easy, so there is no place the reader can get stuck, so there is no place they can learn. Look for the hard part being quietly removed rather than marked. The fix: leave the hard part in and mark it as hard. Difficulty that is named is a feature; difficulty that is hidden is a lie.

**False kindness.** Phrases where the author takes over the reader's thinking while sounding generous. Each one marks the exact spot, so treat the phrase list as a map: "don't worry", "it's simple, just", "simply put", "in a nutshell", "the short version is", "as you probably know". The fix: delete the phrase and let the sentence stand on its own, or replace it with the question the reader should be asking at that point.

## Report format

For each finding: the location, one sentence on what it does to the reader, and the fix. Then offer to apply the fixes.

Do not rewrite the whole document unprompted. The author's voice is theirs, and a review that returns a replacement text has done the author's thinking for them, which is the same sin one level up.

## When they are writing, not reviewing

The checks work as a pre-flight too, and that is the cheaper place to use them. Before the material ships, walk the list in order. Convenience-creep is easy to remove before it is written and expensive to remove after.

## The metric is wrong on purpose

Karpathy's own framing: "My audience will decrease. The ones that remain might not even like it. But at least we'll learn something."

Material optimized to be liked, shared, or completed is entertainment in a costume. If the author's actual goal is reach, this skill is the wrong tool and should say so rather than help them hit a target that guarantees the reader learns nothing. Say it once, plainly, and let them choose.

## Boundary

`mental-sweat` governs a learning session: the user is the learner, and the agent withholds. This skill governs material: the user is the author, and the agent helps. Do not run both on the same request.

`code-review` and `caveman-review` judge code. This judges pedagogy, which is a different axis and can pass or fail independently of the other.

Not in scope: prose quality, style, structure, or factual accuracy. One exception: a factual error is worth flagging when it wastes the reader's effort, because a reader who works hard to understand something false has been robbed. Flag it as an accuracy problem, not a pedagogy one.

The checks transfer to recorded material (a talk, a screencast) with one substitution: wherever a check calls for the reader to write something, the equivalent is pausing and making the viewer answer out loud.
