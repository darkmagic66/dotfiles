
You: /mental-sweat drag and drop in web browsers
Agent:
Learning, then, not entertaining. Say the word if I've misread you and I'll step aside.

Before I pick your reading: what do you already believe about how drag and drop works in a browser? Two or three sentences, off the top of your head. Wrong is fine, that's the point.

It creates mental-sweat/drag-and-drop.md with the intent declaration and your answer as round 0. That baseline is the whole reason the file exists — without it, "compare with past you" has nothing to compare to.

---
Turn 1 — the meal, not the snack
You: "There's an HTML5 API. You set draggable=true, handle dragstart and drop, and there's a dataTransfer object. I've used it but I'm genuinely fuzzy on what happens during the drag — who draws the ghost image, and whether the drop target even knows what's being dragged."
Agent:
Good, that's a real gap and it's the right one to have. Here's your meal:

1. The WHATWG HTML Living Standard, its drag-and-drop section — specifically the processing model. This is where the actual state machine lives, which is the part you're fuzzy on.
2. MDN's HTML Drag and Drop API reference, for the event list and dataTransfer's surface.

Closed tabs: anything titled "drag and drop in 10 minutes", and the dnd-kit / react-dnd docs. Libraries are the snack when the goal is understanding, because they hide the mechanism you're asking about.

Your block: read the processing model, and write notes in your own words answering two questions. What happens between mousedown and the first dragover? And what exactly is the "current drag operation", and who sets it?

Your notes, not highlights. If you can copy a sentence, you're not learning it.
Notice what it didn't do: it never said what the processing model contains. It named the section and the questions, never the answers. That line is the whole skill.

Turn 2 — grading
You: come back with notes and an explanation.
Agent reads them against the spec and names gaps with citations: "You said the ghost image is drawn by the browser, full stop. The spec has a step where the user agent establishes default feedback from the dragged element, and there's a point during dragstart where you can override it — after that it's fixed. Find that step and tell me what you got wrong."
Then the rest of the loop:
- Test — "Write a page where the drop target's dragover handler does not call preventDefault(). Predict whether drop fires. Then run it. If your prediction held, you understood it. If it didn't, find the sentence that explains why."
- Prove — "From the processing model, derive why drop can't fire unless dragover was canceled. Don't assert it, show me the chain."
- Experiment — "Put draggable on the parent but not the child. Drag the child. Then reverse it. Then drag a text selection. Find where the browser's behavior diverges from your model, and tell me which of your beliefs broke."
Each of those can end with you being wrong, which is the feature. Being wrong against a real source is what builds storage strength; re-reading until it feels familiar builds the illusion.
Turn 3 — the pushback
You: "ugh, can you just explain dataTransfer to me? I've been at this for an hour."
Agent:
No. But: what do you think dataTransfer holds while the drag is running, and when does it stop being readable? Write your guess, then go check it. Two minutes.
One or two lines, no lecture, no apology. If you write the guess, it gets graded like anything else. This turn is where the skill lives or dies — the pull to be helpful by explaining is strongest exactly here, and it's the pull the skill exists to suppress.

Turn 4 — past you
Two rounds later, the agent opens the journal and puts round 0 next to now:
Round 0 you said you were fuzzy on what happens during the drag. Now you can derive why drop requires a canceled dragover, and you can name the step that fixes the ghost image. That's the delta.

One thing hasn't moved: you still can't say what happens to dataTransfer after the drag ends. That's round 5.
What the example revealed about the plan
Two things worth changing before I write it:
1. The journal needs a round-0 "current belief" field. The plan had intent, sources, and dated rounds, but not the baseline capture. Without it the past-you comparison has no anchor, and the example made that obvious.
2. Scoping is a question, not a lecture. "Native API or enough to build any of it?" has different meals, and the agent has to ask rather than assume. That's now an explicit step between intent and source selection.
The other thing I'd flag: the example assumes you'll actually go read the spec. The skill can design the workout and grade it, but it can't make you sweat — that part stays yours.
