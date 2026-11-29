# Plan: save the clip transcripts and fix up the catalog

Approved by Kc 2026-11-28 (Session 10). The approved copy quoted lines from
the clips. Here they're replaced with timestamps, because this repo is public
and the speech is the friend's. The full quotes are in
`local/videos/transcripts/` (gitignored).

## Context
Kc asked whether I can work out what is said in each clip, or whether they
have to transcribe it themselves. Whisper (large-v2, already on Kc's PC
and cached) ran locally on the GPU over the voiced and no-voice tracks.
The raw results are in `local/videos/transcripts/`. The GIFs are mostly
for the Steam Workshop page, so they're silent; the transcripts matter
for the video and for choosing moments.

What the first pass showed:
- Most clips are transcribed well enough to use. Whisper can't tell
  speakers apart.
- Some game lines (soldier barks, Central) weren't matched against the
  no-voice track, so they read as if someone said them.
- Two Horde clips came back almost empty; it isn't clear whether there's
  no talking or Whisper failed.
- Content to know about: swearing; off-topic chat (Nov24 1:44-4:00, Nov25
  3:59-4:13); someone says the game crashed (Nov25 4:36); someone mentions
  a de-sync (Nov2720263 3:49).
- Lines showing teamwork: Nov2720265 0:44 and 1:18; Nov272026 3:31-3:40;
  Nov2720263 1:06-1:16 (they agree to swap soldiers, then the CO-OP: SQUAD
  screen).

## Steps
1. Re-run Whisper on the two near-empty clips in 30 s pieces with a lower
   no-speech threshold.
2. Write `local/videos/transcripts/transcript-notes.md` (gitignored): per
   clip mm:ss + line, game lines marked, the speaker left as unknown,
   flags, and the teamwork lines paired with catalog shots.
3. Update `local/videos/clip-catalog.md`: the voice estimates, the crash
   and de-sync remarks as problems, and a note that the Workshop GIFs are
   silent.
4. LOG.md Session 10 prompt log (Python, CRLF).
5. Check tool-log/2026-11-28.jsonl.

## Not in this plan
Making the Workshop GIFs (next request).

## Verification
- Step 1 finds speech or confirms there's none.
- Kc spot-checks three lines by ear (Nov2720265 1:18, Nov25 4:36,
  Nov2720263 1:06).
- The tool-log check.
