# Fireteam: Networked Co-Op: known issues (1.0.0)

Status as of 1.0.0 (2026-11-29, game build 8270065). The last test runs
were 0.9.10-0.9.14, PC host plus laptop partner over direct IP; Steam
joins were last tested with 0.9.8 (2026-11-28), and nothing on the Steam
path has changed since. Every line here comes from a test run recorded in
LOG.md; unconfirmed reports are marked.

## Limits by design
- **Two players only.** Part of the game's network code is fixed at two.
- **The host's campaign only.** The strategy layer (the Avenger) is the
  host's, and only the host saves. Quicksave and quickload are off while
  connected.
- **The host owns every non-soldier XCOM unit:** VIPs, civilians, and
  hacked or mind-controlled enemies. They don't appear on CO-OP: SQUAD.
- **Same mods and DLC on both PCs.** The mod compares the lists when the
  partner joins and names any difference.
- **Add or remove the mod between missions, not mid-mission.** A tactical
  save made with the mod loads without it after the game's missing-mod
  warning ("load anyway"), but some units may misbehave for the rest of
  that mission (seen: a Skirmisher that couldn't act again, a Shadowbind
  copy attacking nothing). Avenger saves don't hold the mod's data.
- **Start the game before accepting an invite.** An invite accepted while
  the game is closed doesn't join.

## Open issues
| Issue | Notes / workaround |
|---|---|
| The partner's screen falls behind on big enemy turns (the Lost, retaliations), and lag grows over a long mission | Each update the host sends gets bigger as the mission goes on (about 180 KB early, 430 KB late in the last runs). When the partner is about 10 s behind, its screen skips ahead to the present, so some animations are skipped. Tip: both players turn on zip mode |
| After a skip-ahead or a mid-mission join, the partner may see a unit in an old spot, a soldier running on past its tile, or lights off around it | Visual only: the game state is right, and the unit snaps to its real tile on its next move |
| After a mid-mission join, the partner's turn countdown can show one turn more than the host's | Visual only; the host's countdown is the real one |
| Partner: a loot marker can stay a turn longer, or show where there's no loot | Visual only |
| Partner: the host's hack closes on the partner's screen without showing the roll or the penalty | The result applies normally; the partner's own hacks show the host's roll |
| Partner: Ctrl+right-click waypoints don't work | Moves without waypoints work |
| Partner: doors can't be opened with a left-click | The hotbar's Open works (the door can still look shut on the partner's screen; it's passable) |
| Partner: the ADVENT crate airlift plays from the wrong place, and the old crate stays visible | Visual only |
| Partner: detection-warning tiles don't show | Ask the host before moving near enemies while concealed |
| Partner: can't move a second soldier while one is still moving | Wait for the move to finish |
| Partner: aiming a grenade or other area ability also shows a move line; healing a soldier the partner doesn't own shows no highlight | Both actions work |
| The host can't save while the partner's action is playing | Save between actions |
| A few enemy effects the game rebuilds after a load can be missing (an Archon's Blazing Pinions in the air, Codex and Avatar warning effects) | The live warnings and the attacks themselves work |
| Unconfirmed: enemies moving in the fog showed health bars and paths on the partner's screen | Reported once (0.8.8); not seen since |
| Unconfirmed: the partner's game crashed a few seconds after joining | Seen twice (0.9.1, 0.9.3); not seen in about eight runs since |

If something misbehaves, **CO-OP: EXPERIMENTAL FIXES** on the tactical screen turns
individual fixes off, or all of them at once with SAFE MODE.

## Fixed during the 0.9 tests
- The partner's hack meter now shows the host's roll (0.9.9).
- The partner's cursor no longer gets stuck after the host's hack (0.9.9);
  the partner's copy of a host's hack closes once the result is in
  (0.9.10).
- Evacs no longer play the tutorial's ending movie on the partner (0.9.10).
- Hacked robots no longer hold up the alien turn, and the host controls
  them from the next XCOM turn (0.9.11-0.9.12).
- A unit with only free actions left (e.g. EVAC at 0 actions) counts as
  able to act (0.9.11).
- The partner's melee attacks go to the tile picked while aiming (0.9.13).
- The partner can leave and rejoin mid-mission (0.9.14).
- Earlier: the Chosen's cutscenes and taunts play on both screens (0.8.9),
  double moves (0.9.5, 0.9.8), and the host staying locked after the
  partner left (0.9.8).
