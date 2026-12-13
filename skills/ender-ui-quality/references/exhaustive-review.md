# Exhaustive review

Run after every frontend change, row 1 included. It goes deep where the code changed, then the measured impact
decides what else to review. Do not sweep the whole app by default, and do not skip a screen by intuition.

## 1. E2E on what changed

- Test the changed flow from start to end as the user does it: enter, act, see the result, leave, come back.
  Use the project's E2E suite when it has one; otherwise drive the running app with Playwright.
- Reproduce the bug before the fix, and run the same steps after it.
- Cover its states: empty, long content, error, loading, keyboard open.
- Widths: 320, 390, 768, 1440 px, and phone landscape. No horizontal overflow, no clipped text, even margins
  and padding, nothing under fixed bars or the notch, scrolls reach their end, touch targets of 44 px, text
  inputs of 16 px.
- Sections 3 and 4 apply to this flow.

## 2. Impact: what else to review

1. List the changed units: each function, component, CSS rule or token in the diff.
2. For every other screen or component, count the units it reaches: callers and imports (`codegraph impact` or
   `affected` when the project has an index, otherwise grep) and, for CSS, selectors that match its markup.
3. Impact % = units it reaches / units changed. Let a script count; do not estimate.

| Impact | Review |
|---|---|
| 50 % or more | Full: the same E2E, widths, touch and focus as the changed flow |
| 1 to 49 % | Only the controls that the shared units reach |
| 0 % | None; list it as not affected |

Raise a screen one level when a unit it reaches can lose data, move money or block access, or when the unit
is global (reset, tokens, root render, focus or scroll handling). The percentage measures reach, not severity.

## 3. Real touch, real engine

Chromium's device emulation hides these bugs. When the UI is used on a phone, tap through it in Safari (iOS
Simulator, or a real phone) and take a screenshot AFTER each step, not only of the resting screen:

- tap a row, open its dialog, close it: with the close button, and by tapping outside when allowed;
- pick an option in every kind of `<select>`; the menu must close and stay closed;
- type in a field and dismiss the keyboard: no zoom left, no page shift;
- go back to the list: same scroll position.

Without a simulator or phone, report "touch not verified in Safari". Never call it verified from emulation.

## 4. Focus

No focus ring may appear or stay after a tap, except on the text field being edited. With the keyboard, every
stop must show one. Check both; fixing one often breaks the other.

| Cause | Fix |
|---|---|
| iOS does not focus a tapped button: focus goes to its nearest focusable ancestor, and closing a dialog returns it there with a ring | No `tabindex="0"` on a scroll container whose children are already focusable |
| Safari matches `:focus-visible` on a tapped `<select>` and on focus restored by script | Track the last input (`pointerdown` with `pointerType === 'touch'`, cleared on `keydown`) and drop the ring only while it is touch |
| Re-rendering and calling `.focus()` on a `<select>` reopens its menu on iOS | Restore focus after a render only when the last input was not touch |
| `:focus` or `:focus-within` draws the ring on buttons, selects and labels | `:focus-visible`, `:has(:focus-visible)` |

Never fix a ring with a bare `outline: none`: the keyboard loses it too.

Keyboard pass: Tab through the page (every stop has a ring), Enter on a control that re-renders (focus stays),
Escape on a dialog (focus returns to its trigger), arrows scroll inner lists.

## 5. Report

- The E2E flow: steps, result before and after.
- The impact table: screen, units reached, %, review done.
- Widths, the engine used for touch, and what was not checked.
