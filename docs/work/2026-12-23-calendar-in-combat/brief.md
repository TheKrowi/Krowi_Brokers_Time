# Brief: A click on the clock in combat says why the calendar does not open
Asked by Krowi. Source: the review of 2026-12-23, asked for together with its fixes.
Status: done, signed (agent, 2026-12-23)

## What you want and why
On Retail and Mists, a click on the clock in combat does nothing, and the first one in a session prints "Interface action failed because of an AddOn".

## Done when
1. On a client with a calendar (Retail, Mists), a left-click without Shift in combat shows the game's own "You can't do that while in combat" message and opens nothing; no blocked-action message appears. Evidence: `repro.lua`; in game on Retail, before the merge.
2. Out of combat a left-click opens and closes the calendar as before. Evidence: `repro.lua`; in game on Retail.
3. Shift and left-click (the Time Manager), the right-click menu, and the clients without a calendar (Era, Anniversary) behave as before, in combat too. Evidence: `repro.lua`.

## Root cause
`Krowi_Brokers_Time.lua`, `OnClick`: it calls `ToggleCalendar()` in combat, which ends in `ShowUIPanel(CalendarFrame)`; the game refuses that from addon code during combat.

## Decisions
None for Krowi: the click only says what the game already refuses. Decided by the session: the game's own text, so it is translated in every language, in the place where the game shows such messages.

A calendar already open when combat starts also gives the message on a click, and stays open: closing it from addon code is refused in the same way, and Escape still closes it.

More decided by the session:
- "In combat" is what `InCombatLockdown()` says at the click, which is when the game refuses the call.
- Ctrl and Alt change nothing: with a left-click they open the calendar today, so they give the message too. Other mouse buttons still do nothing.
- Text only, no sound: the addon plays none anywhere else.

Brief check: 2026-12-23, Sonnet, 22 cases, 1 conflicts, 4 gaps: the conflict fixed in *Done when* 1, the gaps answered above

## Rollout
1. The repo's `docs/sdlc-playbook.md`, which it does not have yet, as its own commit.
2. A pull request into `main`, merged by the session after the in-game check and a clean review.
3. The release, later and on Krowi's go.

## Undo
Revert the PR's merge commit. Nothing is live for players until a release; a local client gets the old code back with `Deploy.ps1`.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none in the rollout.
- Taint: one protected call fewer in combat.
- Clients, other addons, saved variables, locales, embedded libraries, data snapshots: no change beyond what is named above.

### Rules nothing enforces
The review before the merge.

## Needs you
None for the fix.

## Out of scope
The calendar opened out of combat inside a Mythic+ key, an encounter or a PvP match (`CLAUDE.md`, *Taint-sensitive areas*).