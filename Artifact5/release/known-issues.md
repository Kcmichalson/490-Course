# Fireteam: Networked Co-Op: known issues (1.1)

Status as of `1.1.0` (2026-12-10, game build `8270065`). PC host plus laptop partner over
direct IP through 1.0.19; the Steam join is tested in the 1.1 friend run
(checklists/release-11-friend.md). Every line here comes from a test run recorded in
LOG.md; unconfirmed items are marked.

## Limits by design
- **Two players only.** Part of the game's network code is fixed at two.
- **The host's campaign only.** The strategy layer (the Avenger) is the
  host's, and only the host saves. Quicksave and quickload are off while
  connected.
- **The host owns every non-soldier XCOM unit:** VIPs, civilians, and
  hacked or mind-controlled enemies. They don't appear on CO-OP: SQUAD.
- **Same mods and DLC on both PCs.** The mod compares the lists when the
  partner joins and names any difference.
- **Add or remove the mod between missions, not mid-mission.** Solo tactical saves and Avenger saves made without starting a co-op session no longer embed the mod's passive (`X2TC_CoopRules`, verified in `1.0.5` `m7-105-pc-2`). XCOM 2 still marks any save written while the mod is enabled in the launcher (`Missing required DLC`), so click `LOAD ANYWAY` if disabling `X2TacticalCoop` later; tactical saves made *during* a connected co-op mission still reference `X2TC_CoopRules`.
- **Multi-part mission transitions disconnect between segments.** Missions that change maps mid-mission (*Lost and Abandoned*, *Shen's Last Gift*, Chosen Strongholds, Operation Leviathan) close the session when the segment map unloads; re-host on the next segment and rejoin (`1.0.5` verified Stage 1→2 in *Lost and Abandoned* loads the right segment map).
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
| Partner: ADVENT crate airlift plays from the wrong place, and the old crate stays visible | Visual only |
| Partner: after a `Reload`, the ammo bar can stay empty; flashbang `"Blinded!"` flyover can miss | Visual only; the ammo and status apply normally |
| Partner: joining mid-turn in a cutscene-heavy mission (seen on *Lost and Abandoned* Part 1) can leave `"THE LOST"` banner up until the next XCOM turn; skipped Lost deaths can leave dead models standing | Clears on the next XCOM turn; dead units cannot act |
| Partner: aiming a grenade or other area ability also shows a move line; healing a soldier the partner doesn't own shows no highlight | Both actions work |
| The host can't save while the partner's action is playing | Save between actions |
| A few enemy effects the game rebuilds after a load can be missing (an Archon's Blazing Pinions in the air, Codex and Avatar warning effects) | The live warnings and the attacks themselves work |
| After a join refused for a mod difference, the partner's next invite can be ignored (seen once, 1.1.0) | Click CO-OP on the main menu (it cancels the old join), then accept the invite or use JOIN (STEAM) |
| Unconfirmed: enemies moving in the fog showed health bars and paths on the partner's screen | Reported once (0.8.8); not seen since |
| Seen once (1.0.18): the partner's screen showed an enemy's death a few seconds before the host's | Visual only; the cause is not known |
| Unconfirmed: the partner's game crashed a few seconds after joining | Seen twice (0.9.1, 0.9.3); not seen in about eight runs since |

If something misbehaves, **CO-OP: EXPERIMENTAL FIXES** on the tactical screen turns
individual fixes off, or all of them at once with SAFE MODE.

## Fixed in 1.0.1–1.1.0
- **1.0.1:** Early partner drop before replay starts no longer blocks rejoins; leaving via `CO-OP: LEAVE` no longer shows `HOST DISCONNECTED`; main-menu `CO-OP` box adds `CANCEL` so Escape no longer opens `JOIN BY IP`.
- **1.0.2:** Stale connections from an earlier mission no longer drop the real partner after 60 s.
- **1.0.3:** Added the main-menu update notice window (`X2TC_CoopUpdateNotice`).
- **1.0.4:** Chunked mod/DLC handshake and 800-byte remote-command size guard fix disconnects when 42+ mods are active.
- **1.0.5:** Multi-part Stage 2/3 map load (`PlotMapName`), inspecting spent and partner soldiers view-only with greyed-out abilities, partner detection tiles, session-only rules for solo saves, and pause-menu hotkey guard.
- **1.0.9-1.1.0:** the co-op room (join by Steam or IP, rejoin, the last mission's results), faster mid-mission joins (past animations skipped), the camera follows only the partner's selected soldier, the lost-host message returns to the room, no "OPPONENT LEFT" box after co-op, no challenge-mode score screen on the partner, and Verbose off by default.
- **1.0.7 (tested LAN):** Removed `X2TC_Action_CameraFollowUnit` override (`0 class overrides`), added follow-cam toggle + vanilla `UIMissionSummary` on partner (`MAIN MENU`), and added simultaneous client soldier moves (`checklists/patch-107.md`, `m7-107`).
- **1.0.8:** Moved `CO-OP: FOLLOW CAM [ON/OFF]` into the `Co-op` dropdown, hid partner `CO-OP: END TURN (READY)`, restored single-player-style follow on own/VIP moves with `Tab` camera break and P1-action input lock, polished simultaneous client moves (immediate path hide and no double-queuing on a moving unit), and hardened `DoNoiseAlert` scrub (`Pre`/`PostBuildVisualizationFn`).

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
