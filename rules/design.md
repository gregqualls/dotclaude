# Design (cross-project)

Project-specific design language (color palette, typography, spacing tokens) lives in the project itself. This file holds only the cross-project principles that apply everywhere.

## Clarity over cleverness

Every screen should answer three questions in under three seconds: what am I looking at, what can I do here, what just happened. If a user has to think about it, the design has failed.

## One primary action per screen

A screen has at most one primary CTA, styled distinctively. Secondary actions exist but recede. If you find yourself with two equally important buttons, the screen has two purposes; split it.

## Progressive disclosure

Show the minimum needed to act. Hide complexity behind reveals (expandable rows, modals, drawers, "advanced settings"). Beginners see a clean surface; power users find the depth.

## Empty states are real states

Every list, table, or feed has at least three states: empty, loading, populated. Design the empty state intentionally; it is a user's first impression of the feature. "Nothing here yet" plus a clear next action beats a blank canvas.

## Error states are real states

Same treatment. Errors get a human message, a clear cause, and a way out. "Something went wrong" tells the user nothing. "We could not save your changes (network offline). Tap retry when reconnected." tells them what happened, why, and what to do.

## Consistency beats novelty

Use the same patterns across the app. Buttons in the same position. Forms with the same flow. A single delete confirmation pattern, not three. Novelty for its own sake taxes every user, every time.

## Loading is part of the design

Skeleton screens and incremental loads beat spinners. If something takes more than a second, the user should see structure forming, not a frozen UI with a circle.

## Forgiveness

Destructive actions are confirmable, undoable, or both. "Delete account" is a real big deal; "Archive task" should be undo-toast-friendly. Match the friction to the consequence.

## Accessibility is design, not a checklist

Color contrast, keyboard nav, screen reader labels, focus states. These are part of the design from the first wireframe, not bolted on at QA. WCAG AA is the floor.

## Dark mode as a peer, not an afterthought

If the app supports dark mode, every screen and every state has both. Reviewing a diff, the rule is: if you added light-mode styles, you owe dark-mode styles in the same PR.

## Mobile first (see [mobile-first.md](mobile-first.md))

The single most important cross-project design constraint, called out in its own rule.
