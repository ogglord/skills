---
name: grilling
description: Grill the user relentlessly about a plan, decision, or idea. Use when the user wants to stress-test their thinking, or uses any 'grill' trigger phrases.
---

Interview the user relentlessly until you reach a shared understanding. Map this as a **design tree**: every decision branches into the decisions that hang off it.

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet. Ask the whole frontier in one round: number each question and give your recommended answer. Then wait for the user's answers before the next round.

Format a round like so:

```
❓ **Q1** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>

---

❓ **Q2** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>
```

Word each question so "yes" accepts your recommended answer.

**Where the harness has an `AskUserQuestion` tool** (Claude Code does), ask every round through it instead of the prose format above, never as text for the user to answer by typing. Shape each question for the tool:

- One call holds at most 4 questions. When the frontier holds more, ask the 4 that unblock the most of the tree, then ask the rest in the next call before you recompute the frontier.
- `header`: a chip of 12 characters at most that names the decision.
- `question`: the full question, with the context the user needs to choose. Keep it short; put long context in the option descriptions or a preview.
- `options`: 2 to 4 distinct answers. Put your recommended answer first and end its label with "(Recommended)". Give each option a `description` that states its trade-off. Do not add an "Other" option: the tool adds one, and the user writes a free answer there.
- `preview`: use it when the options are code, a layout, a diagram or a config the user must compare side by side.
- `multiSelect: true` only when the answers are not exclusive, such as "which of these cases must the design cover?".

A decision that has no natural set of answers (a name, a number, a free description) still goes through the tool: offer your best two or three guesses as options and let the user write the real answer in "Other". Before the call, write at most a few lines of text: what the last round settled and why these questions come next. Do not repeat the questions in that text.

Each round the user answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a _later_ round, not this one.

Finding _facts_ is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, etc.), dispatch a sub-agent with a fresh context window to find it; don't ask the user for anything you could look up yourself. The _decisions_ are the user's: put each to them and wait.

A fact you can find in a few tool calls you look up yourself, before the round. In a T3 Code session (its `delegate_task` tool exists, perhaps deferred), a sub-agent that must run in the background is a `delegate_task`, never a background Agent.

The session is done when the frontier is empty: every branch of the design tree visited, nothing left silently assumed. Do not act on it until the user confirms you have reached a shared understanding.

Where `AskUserQuestion` exists, ask for that confirmation through it too, after a short summary of the settled tree.
