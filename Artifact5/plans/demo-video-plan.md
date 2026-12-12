# Demo video plan (approved 2026-12-12)

Assignment: a 60-120 s demo video of the moonshot, made by a script in demo/,
with captions, committed as an .mp4. Kc handles the portfolio card; this job
is only the video.

## Decisions (Kc, 2026-12-12)
- Name on screen: **Fireteam: Networked Co-Op** (matches LOG.md; Kc first said
  "Tactical Co-op", then chose this one).
- Captions: required by the assignment. The showcase-guide "no captions or
  editing" rules were for online sharing and do not apply to this submission
  (Kc: "free reign"). The showcase-guide content rules still hold where they
  matter for the public repo: unofficial, free, only claim what tests showed,
  no Claude or course mention (LOG.md Session 8 answers).
- Audio: game sound only (no voice chat, so no swearing or crash lines).
- Script and mp4 both go in demo/ in the public repo.

## Method
ffmpeg driven by one Python script, demo/build_demo.py. Raw footage stays in
local/videos/ (gitignored); intermediates go in local/demo-build/.
1. Cut fixed sections from the no-voice clips and the friend's recording.
2. Title and end cards are plain text on a solid colour (ffmpeg only).
3. Captions are an .ass file the script writes, burned in.
4. Hard cuts, concatenate, write demo/fireteam-demo.mp4.
5. ffprobe check: fail if the length is outside 60-120 s (target ~90 s,
   well under 100 MB).

## Storyboard (~90 s)
1. Title card (~5 s): name, "two players, one squad, one XCOM 2 mission",
   unofficial / free / not endorsed by Firaxis or 2K.
2. CO-OP: SQUAD screen and the soldier swap (no-voice clip).
3. Side by side: host left, partner right, the mid-mission hand-over
   (host Nov2820262 164.8-193.5; partner clip at +205.6 s; the partner's
   own game sound).
4. Partner acting under FRIENDLY ACTION: Reaper in Shadow, the Haven fight.
5. The Hunter (Chosen) kill by the partner's soldier.
6. End card: what it does, how it works (host authoritative, the partner
   follows live), what was tested, build 0.9.8 footage, mod 1.1.0, game
   build 8270065, two players only.

## Keep out
The Start menu and Claude Code window (Nov 282026 1:05-1:37), Discord
notices and the Discord name at the end of the friend recording (35:15+),
the lag stall (Nov272026 1:30-2:40), the "Game crash" and "de-sync" audio,
the stuck-cursor stretch, any soldier names, anything naming Claude or the
course.

## Verification
ffprobe duration, resolution, audio stream; extracted frames read to check
captions are legible and no excluded content is on screen.
