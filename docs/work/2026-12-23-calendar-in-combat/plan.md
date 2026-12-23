# Plan: A click on the clock in combat says why the calendar does not open
Brief: [brief.md](brief.md). Status: done

## Files that change
`Krowi_Brokers_Time.lua`, `CLAUDE.md`, `docs/sdlc-playbook.md` (new), `_Packaging/Changelog.md`

## Order of work
The fix was built in the review of 2026-12-23; the test came after it. A departure from test first, made good by running the test against `main` without the fix.

## Risks
The fix leaves something out that should show or open: the unchanged cases in `repro.lua` cover that.

## Proof
- `& "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\lua51\lua.exe" docs\work\2026-12-23-calendar-in-combat\repro.lua`: every line PASS. On `main`: 1 of 5 fails.
- In game: Retail 12.1.7 (71586), 2026-12-23, on a Titan bar, on a training dummy: in combat (`InCombatLockdown()` true) a click showed "You can't do that while in combat", the calendar stayed closed and no `ADDON_ACTION_BLOCKED` fired; out of combat a click opened the calendar and the next one closed it. No Lua error in BugGrabber.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| None from `/code-review` (medium, 2026-12-23) | - | none: nothing found |
| Taint review: nothing new; the guard is Blizzard's own condition for refusing the call | - | none: one protected call fewer |