# Mobile first

## Design for 375px first

Start every UI design at 375 pixels wide (the iPhone SE / 13 mini, the smallest phone size you cannot ignore). Get it working there. Then progressively enhance up.

If you design at desktop and squeeze down, you ship a desktop UI with a hamburger menu bolted on. If you design at 375 and fan out, you ship a UI that respects every screen.

## Tailwind discipline

Default classes apply at the smallest breakpoint. `md:` and up are progressive enhancements.

```html
<div class="flex-col gap-2 md:flex-row md:gap-6">
```

Reads as: column on mobile, row on tablet and up. The mobile state is the base.

Do not write desktop styles and override with `sm:hidden`. That is mobile-as-an-afterthought wearing a costume.

## Touch targets

Minimum touch target is 44x44 px (Apple HIG) or 48x48 (Material). Buttons, checkboxes, and inactive-looking icons that are actually tappable all need real hit area. Visual size and tap area are different things; pad the wrapper if the visual is small.

## Single-thumb reach

Critical actions live in the bottom half of the screen on mobile. The thumb cannot easily reach the top corners. Headers and titles up top; primary actions down low or floating.

## Avoid hover-only affordances

`:hover` does not exist on phones. Anything important must be visible without hover, or revealed by a tap that does not also fire the underlying action.

## Test at the breakpoints that matter

- 375 (iPhone SE/13 mini)
- 414 (iPhone Plus/Pro Max)
- 768 (iPad portrait)
- 1024 (iPad landscape, small laptop)
- 1440 (typical desktop)

Do not blindly trust devtools resize. Test the real golden path on a real phone at least once per feature.

## Performance is a mobile-first concern

Mobile is where slow sites bleed. JavaScript bundle size and unoptimized images hurt phones twenty times worse than desktop. Lazy-load non-critical assets, ship the smallest hero image that looks right, and never block first paint on optional analytics.
