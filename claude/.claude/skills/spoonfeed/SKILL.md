---
name: spoonfeed
description: Walk the user through a list of tasks, todos, decisions or open questions ONE AT A TIME, each with its action items and the facts needed to decide, then grill them on it before moving to the next. Use when the user types /spoonfeed, or says "spoonfeed me", "walk me through my todos", "go through these one by one", "hand me the decisions one at a time", or asks to be given tasks/decisions from a GitHub tracker, plan, issue or list without a wall of text. Use it any time the user must answer several things and a single long message would scroll the first item off screen.
---

# Spoonfeed

Hand the user their tasks **one at a time**. The terminal shows the newest output at the bottom, so a long message with five items forces the user to scroll up to item 1 every time they answer. One item per message means the item and its question are always the last thing on screen, and the user can ask questions or look something up before deciding.

This skill combines that pacing with the interview discipline of `/grill-me` (the `mattpocock-skills:grilling` skill): each item is pressed until its decisions are actually settled, with a recommended answer for each question.

## 1. Build the queue (silently, before the first message)

Find the source. Use what the user pointed at: a GitHub issue or comment (`gh issue view`, `gh api`), a `plans/` file, a spec, a todo list, or items already discussed in the conversation. If they gave none, use the most recent list of tasks in the conversation; if there is none, ask which source, once.

Read the source yourself, and do the research now, not per item. For each task gather:
- **What it is**, in plain words, and why it exists.
- **Action items**, split into *yours* (the user's) and *mine* (the agent's).
- **Facts for deciding**: current state in code or the tracker, with file paths, commit ids, numbers. Verify facts against the repo or tracker rather than trusting the source text; a stale detail in a todo is worse than none.
- **Decisions needed**, each with a recommended answer and a one-line reason.

Do the finding yourself. Never ask the user for something you can look up. If several items need independent lookups, parallelize them (subagents) before starting, so no item stalls the conversation later.

Order the queue so settled decisions unblock later ones (the design-tree idea from grilling): an item whose answer changes another item's questions goes first. Otherwise keep the source's order.

## 2. Present one item per message

First message only: a short header, one line: how many items there are, in what order, and "reply `next` to move on, or ask me anything". No summary of the items. Then immediately item 1 in the same message.

Every item message uses this shape, kept short enough to fit on one screen:

```
### 2 of 5: <task title>

**What it is:** <1-3 sentences>

**Facts:** <only what bears on the decision; paths, commits, numbers>

**Your part:** <what only the user can do or decide, or "nothing">
**My part:** <what the agent will do once decided>

❓ **Q1** - <decision title>: <question, worded so "yes" accepts my recommendation>
➡️ <recommended answer and the reason in a clause>

❓ **Q2** - ...
➡️ ...
```

Rules that keep it usable:
- **The item ends with its questions, as the last thing in the message.** Nothing after them: no recap, no "let me know". That is the whole point of the skill.
- Ask all the questions of an item whose prerequisites are settled in the same message (a round), numbered, each with a recommendation. A question that depends on another open question waits for the next round.
- If an item has no decision, say so and make the closing line a single confirmation: "Anything to change, or `next`?"
- No tables wider than the terminal, no walls of bullets. If the facts run long, keep the three that matter and offer the rest ("say `more` for the full diff").
- Never present two items in one message, even tiny ones, even when asked to hurry. If the user says "just give me all of them", they can say so explicitly; then batch what they asked for.

## 3. Grill, then settle

After the user answers, do not jump to the next item by reflex.
- If an answer opens new questions, or is vague, or conflicts with an earlier decision or with what the code does, ask the next round for the same item. Keep going until the frontier is empty: every decision on that item is answered and nothing is silently assumed.
- Restate the settled decisions for the item in two or three lines ("Locked: ..."), then give the next item in the same message, per the shape above. The restate goes above the new item so the new item's questions stay last.
- If the user asks a question, answer it fully (look it up if needed), then re-ask the open question at the end of that message so it is again the last thing on screen.
- `skip` parks the item and moves on; `back` returns to the previous one; `list` shows the remaining items as titles only (one line each).

Do not act on an item (edit files, post comments, push) while walking the queue unless the user tells you to. Walking is for deciding.

## 4. Close

When the queue is empty, send one message: the decisions locked per item (one line each), anything parked, and the next step as a command or an offer. Record the decisions where the project keeps decisions (the tracker issue or `plans/` file the items came from), since a decision that lives only in chat is lost. Offer that rather than doing it silently if the destination is outward-facing (a GitHub comment).

## Why these choices

- One item per message: the latest output is the only part of the terminal the user reliably sees.
- Questions last: it removes the scroll-up that motivated this skill.
- Recommendations on every question: the user can answer "yes" quickly and only spend attention where they disagree.
- Research up front: the user's turns should be decisions, not waiting.
