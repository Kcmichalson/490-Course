# LWOTC in co-op: what its multiplayer checks skip (goal 6b)

Session 17, 2026-12-07, Claude. Code reading only; no LWOTC game was played. Source:
Kc's copy of LWOTC 1.1.0 in local/refs/lwotc-1.1.0 (paths below are under
`LongWarOfTheChosen\Src`). SDK = `...\XCOM 2 War of the Chosen SDK\Development\SrcOrig\
XComGame\Classes`. Game build 8270065.

**License:** no license file for LWOTC itself (only `.scripts\X2ModBuildCommon\LICENSE`,
the build scripts; the README doesn't mention one). So, as decided before: no LWOTC
code in this mod; lines are quoted here only as references.

## Why LWOTC sees a multiplayer game
From HOST on, the engine reports a multiplayer game on both PCs
(`XENGINE.IsMultiPlayerGame()`, native; X2TC_CoopSPRules header). Any mod that checks
that function treats a co-op mission as PvP.

A different flag stays off in co-op (strong guess from source): the battle's own
`XComGameState_BattleData.IsMultiplayer()` returns `bMultiplayer` (SDK
XComGameState_BattleData.uc L870-873), which only the multiplayer lobby sets
(SDK UIMPShell_Lobby.uc L645). A campaign mission's battle data comes from the strategy
layer, so it should be false. To confirm in a test: log it during a co-op mission.

## Every multiplayer check in LWOTC 1.1.0 (found)
A search of all .uc files for IsMultiplayerGame, IsMultiplayer, eNetworkGame, NetMode and
the MP game info classes finds four.

### 1. Abilities for units created mid-mission (the one that matters)
`LW_Overhaul\Classes\X2DownloadableContentInfo_LongWarOfTheChosen.uc` L1864-2020,
`FinalizeUnitAbilitiesForInit`, returns at once in multiplayer:

    if (`XENGINE.IsMultiplayerGame()) { return; }        (L1874)

The game calls this hook when a unit's abilities are set up. Units already on the map
when the host clicks HOST were set up in single player, so they are fine. Units created
after HOST, on the host (the partner only replays them), skip all of it:
- **Infiltration modifier** on aliens (`InfiltrationTacticalModifier_LW`, L1879-1893):
  reinforcements and other spawns don't get the mission's infiltration-based
  adjustment.
- **Rebel upgrades** (HP T1/T2, grenade) for rebels and rebel proxies created mid-mission
  (L1895-1933).
- **Weapon binding** for enemy abilities listed in `PrimaryWeaponAbilities` /
  `SecondaryWeaponAbilities` (L1937-1950; `Config\XComLW_Overhaul.ini` L340-369:
  Bladestorm, Lightninghands, CloseCombatSpecialist, Shredder, the Chosen's ammo
  abilities and others). Guess: an ability left without its weapon doesn't work
  for that unit (no damage, or not offered to the AI).
- **Evac flare** ability for units carrying one (L1990-2000).
- **The Banisher's knife swap** (L2003-2018).

Who is affected (guess): reinforcements, the Chosen arriving mid-mission, units
spawned by abilities, and rebels added mid-mission. This is the "possible but not
exact" gap from the 2026-11-21 audit.

### 2. Toolbox options menu
`LW_Toolbox_Integrated\Classes\XComGameState_LWToolboxOptions.uc` L184-202: in
multiplayer the options screen shows only camera rotation. It uses BattleData
(`BattleData.IsMultiplayer()`, L187), so in co-op the full menu should show (guess,
by the flag above). Cosmetic.

### 3. Perfect Information shot wings
`PI_Integrated\Classes\XCom_Perfect_Information_UITacticalHUD_ShotWings.uc` L242: the
aim-assist bonus is left out of the HUD breakdown in multiplayer. The game's own aim
assist has no multiplayer check (SDK X2AbilityToHitCalc_StandardAim.uc L766-775), so
in co-op the breakdown may show less than the real chance (guess). Display only.

### 4. XModBase aim calc, flanking crit
`XModBase_Core_2_0_2\Classes\XMBAbilityToHitCalc_StandardAim.uc` L494-504: in
multiplayer a flank gives the flat MP crit bonus, as the stock calc does. This
calc extends the stock one (L17) and asks every effect for modifiers with its own class
(L506-520), so our X2TC_CoopRulesEffect (ClassIsChildOf check, L52) should turn it
back into the shooter's own flank crit, as in vanilla co-op. LWOTC's config doesn't
change MP_FLANKING_CRIT_BONUS. Code reading; check a flank crit in an LWOTC test.

## Other things checked
- **Class overrides:** LWOTC's Config\XComEngine.ini has 14 ModClassOverrides lines,
  2 commented out. The tactical ones (X2Action_MoveClimbWall, XGAIBehavior_Civilian,
  UIEffectListItem) don't touch anything this mod overrides (none since 1.0.7) or
  hooks by class name. No conflict found.
- **LWOTC's other FinalizeUnitAbilitiesForInit hooks** (Officer Pack L203, Toolbox
  L154, Better Second Wave Support L214) have no multiplayer check.
- **Mod lists:** LWOTC brings many mods; the paced handshake passed with 53 (1.0.8 run).

## What we can do on our side
- **Re-run the skipped part ourselves:** not possible cleanly. The skip is inside
  LWOTC's own function; redoing it means copying its logic (no license) or building
  against LWOTC's classes to read its config lists (a build-time dependency on LWOTC
  for every player). Not recommended.
- **Make the engine report single player:** native; not possible (X2TC_CoopSPRules).
- **Nothing else needed for checks 2-4** (cosmetic, or already covered).

## If LWOTC adds a config switch: a soft dependency (SurferJay, via Kc)
Correction: I said earlier (chat, 2026-12-07) that flipping an LWOTC config value would
make LWOTC a build dependency for every player. SurferJay (Discord, 2026-12-07, pasted
by Kc) explained two ways around it; not yet tried by us:
- **By INI:** if Fireteam's config loads after LWOTC's, Fireteam's own config can set
  the value. Order of config loading between mods: not checked.
- **A soft dependency:** build against a stub of the LWOTC class (enough to compile)
  and only touch it behind a check that LWOTC is active, e.g.
  `` if (`MyUtils.IsModActive('LongWarOfTheChosen')) SomeFnThatWouldCTDOtherwise(); ``
  SurferJay: "All the stub does is let the mod compile. It's trying to read/write
  non-existent classes at runtime that CTDs." What crashes: reading a class that
  doesn't exist, and entering a function with a local whose type doesn't exist. So the
  gated code goes in its own function.
- Their advice: give Ted the need and let him choose the form. The BattleData check
  above needs nothing on our side; a config switch would use one of these two routes.

**Building against another mod (SurferJay, Discord 2026-12-07, pasted by Kc):**
- XComEngine.ini: add the other mod to `[Engine.ScriptPackages]` NonNativePackages
  above ours ("KEEP YOUR MOD BOTTOMMOST"), and to `[UnrealEd.EditorEngine]`
  ModEditPackages.
- Put the other mod's source in the SrcOrig folder you build against. Advice: not the
  whole LWOTC stack; a stripped stub of just the class with the config var.
- **Our rules (check before doing it):** both steps touch the SDK (SrcOrig, and
  possibly the SDK's own XComEngine.ini, depending on which file is meant; not
  checked). AGAINST hand-editing the SDK's shipped files (AGENTS.md), so this needs a
  plan, a toolchain decision by Kc, and probably a copy of the build setup rather than
  the SDK itself. A stub of LWOTC's class is also LWOTC-derived code (no license);
  keep it to the class and variable names only, and out of the repo (local/).
- **The struct gotcha (Zelfana and SurferJay, an earlier thread Kc linked,
  2026-02-13):** a variable of another mod's struct type anywhere in a function
  (even a local in a function that's never called) makes the dependency hard: the mod
  fails to load without the other mod. Workaround they used: avoid the struct-typed
  local (e.g. a `for` loop over the array instead of `foreach` with a struct
  variable). Zelfana also listed it as a third crash case. Test a soft dependency by
  launching without the other mod.

## What to ask LWOTC (draft for Kc; not sent)
Kc (2026-12-07), from a Discord exchange Kc was shown: "Ted [LWOTC dev] is open to
adding more hooks and stuff". Smallest change, which keeps PvP as it is:

> Hi Ted, I'm making Fireteam, a free mod for two-player online co-op in WOTC
> tactical missions (Workshop item 3847962847). When the co-op session is connected,
> the engine reports IsMultiplayerGame() = true, so LWOTC's
> X2DownloadableContentInfo_LongWarOfTheChosen.FinalizeUnitAbilitiesForInit returns
> early (L1874 in 1.1.0) for units created mid-mission: reinforcements miss the
> infiltration modifier and their weapon-bound abilities. Would you consider checking
> the battle's own flag instead, as your Toolbox options already do:
> `BattleData = XComGameState_BattleData(...GetSingleGameStateObjectForClass(class'XComGameState_BattleData', true)); if (BattleData != none && BattleData.IsMultiplayer()) return;`
> It's only true for lobby PvP matches, so multiplayer behaves as now. Happy to
> test a build.

Before sending (Kc): confirm with a log line that `BattleData.IsMultiplayer()` is false
in a co-op mission (the claim above is from source). Kc's earlier rule was to hold the
message until Fireteam has a following; Kc decides whether Ted's openness changes that.

## Test, when LWOTC is next run in co-op
1. Mid-mission reinforcements: compare their abilities with a single-player run
   (Verbose logs, or the HUD's enemy info).
2. A flank crit by a soldier: the breakdown shows "Flanking (co-op)".
3. Log `BattleData.IsMultiplayer()` once at HOST (needs a one-line Verbose log; not
   written).
