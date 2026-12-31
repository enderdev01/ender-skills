# Using the Transitions recipes

`transitions-ds` has a recipe per component and state, a state matrix, and adapters for Radix, shadcn and Base UI.
`transitions-dev` has the rest of the library. Emil's skills hold the judgement. Use them together, in this order:

1. **Should it move?** The frequency gate in `emil-design-eng` decides. Its "no" beats any recipe.
2. **Which recipe?** Find the component in `transitions-ds/_state-matrix.md` and open only that recipe file, plus
   `_adapters.md` when the project uses a component library. Fall back to `transitions-dev`.
3. **Apply the corrections below**, then review the result with `improve-animations` in `review` mode.

## When they disagree

| Point | Do |
|---|---|
| Command palette, keyboard shortcuts, 100+ uses a day | No animation, although `transitions-ds` maps the palette to its dialog recipe |
| Drag, flick, springs | `gestures`: velocity of the last move of the drag, not the average the sheet recipe uses |
| Duration of non-overlay UI | Emil's limit, under 300 ms, even if the recipe is longer |
| Removing a list row | Fade and close the gap together; the recipe's fade-then-fold takes about twice as long |
| Label swap that changes a button's width | Lock or tween the width (`button-loading`, `card-resize`). Emil's "never animate width" does not justify a jump |
| A live number | `number-subtle-change`, only on the digits that change; none if people must read it while it updates |

## Corrections every recipe needs

- **Durations in JS:** never a bare `parseFloat`. Minifiers turn `300ms` into `.3s` and the exit is cut short. Use the
  `toMs` helper in `transitions-ds/_adapters.md`, or wait for the element's animations to finish.
- **Reduced motion:** many recipes set `transition: none`. Keep the opacity and color fades; drop movement, scale and blur.
- **Tokens:** `_tokens.css` and `_root.css` define `--ease-out` and `--ease-in-out` as the weak built-in keywords. When the
  project, Tailwind v4 or Emil's skills already define them, leave those two out. The project's own tokens win.
- **Hover:** put every `:hover` rule inside `@media (hover: hover)`; several recipes do not.
- **Untrusted text:** the toast-stack recipe assigns `innerHTML`. Use `textContent` for anything that is not fixed markup.
- **Overlays:** the plain-HTML recipes only animate. Focus, Escape and `inert` come from the component library or the
  native element.

## Limits

Do not run the `npx transitions-*` commands, sign up, or install the Pro skill unless the user asks. When a recipe is
marked Pro, build the motion from `_motion-rules.md` and the tokens.
