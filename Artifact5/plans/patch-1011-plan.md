# Patch 1.0.11 plan (Session 17, 2026-12-07): mod-list helper, stage A

Approved by Kc: "that mod difference thing seems sensible for me, go for it. Figure out
in what stage each part can be implemented." Roadmap suggestion 4 (the mod-list
helper), moved up by Kc on 2026-12-07. Development build only; no Workshop update until
1.1. Game build 8270065. Builds on 1.0.10 (not yet built or tested).

## Today (found)
- The handshake compares both games' mod and DLC names (X2TC_CoopSession.ContentList,
  from the game's Helpers.GetInstalledModNames / GetInstalledDLCNames, SDK Helpers.uc
  L103-104).
- On a mismatch the partner sees "CO-OP: DIFFERENT MODS OR DLC" with at most 5 differing
  names (CONTENT_DIFF_DIALOG_MAX) and an OK button. The host only writes a log line.

## Stages
- **A (this build):** a COPY LIST button and a host message.
  - The mismatch dialog gets a second button, COPY LIST. It puts the whole difference
    on the clipboard (PlayerController.CopyToClipboard, Engine PlayerController.uc
    L509), one item per line, with no cap, and shows "mod list copied" in the co-op
    status line. The dialog's text stays capped at 5.
  - The host gets the same dialog when the partner's list differs, instead of a log
    line only.
  - Dialog buttons: OK (accept) and COPY LIST (the dialog's cancel button; the game
    passes 'eUIAction_Cancel', UIDialogueBox.uc L459-469). Both close the dialog.
- **B (later, needs a toolchain decision):** readable mod names. Mods can declare a
  display name through the Highlander's CHModDependency (Highlander
  CHModDependency.uc L59-130), but the mod builds against SrcOrig, which doesn't have
  that class. Building against the Highlander is a toolchain change, and many mods
  don't set a name (guess). Not now.
- **C (not possible as far as found):** Workshop links. Neither the SDK nor the
  Highlander has a call that gives a mod's Workshop ID (searched both).

## Checks
- Syntax check; CRLF.
- Test (checklist): the laptop with one extra mod joins the PC. Both get the dialog;
  COPY LIST on each, paste into Notepad: the full list, one per line.
