#!/usr/bin/env python3
"""Builds the Fireteam: Networked Co-Op demo video (demo/fireteam-demo.mp4).

What it does
  1. Cuts fixed sections out of the raw gameplay recordings in
     local/videos/ (gitignored; the footage itself is not in the repo
     except as the finished mp4).
  2. Adds a title card and an end card (plain text on a solid colour).
  3. Burns in captions from an .ass file this script writes.
  4. Joins everything with hard cuts and checks the length with ffprobe
     (the assignment needs 60 to 120 seconds).

Needs: ffmpeg and ffprobe on PATH (with libass), Python 3.
Run:   python demo/build_demo.py
Raw footage paths and cut times are in SEGMENTS below. Audio is game sound
only: the no-voice copies for the single-screen clips, and the partner's own
recording (which has no voice chat) for the side-by-side.
"""
import json
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
CLIPS = ROOT / "local" / "videos" / "clips"
NOVOICE = CLIPS / "no voices"
BUILD = ROOT / "local" / "demo-build"          # gitignored scratch folder
OUT = HERE / "fireteam-demo.mp4"

W, H, FPS = 1920, 1080, 30
BG = "0x0d1117"
MIN_S, MAX_S = 60.0, 120.0

# Raw sources (see local/videos/README.md for what each one is).
HOST_SBS = CLIPS / "MomentsclipfromNov2820262.mp4"       # host screen, build 0.9.8
PARTNER_REC = CLIPS / "2026-11-28 17-54-29.mp4"          # partner screen, game sound only
PARTNER_OFFSET = 205.6   # partner time = host time + this (lined up on a shared black frame)

# kind: card | clip | sbs.  start/dur are seconds into the source.
# caps: (offset_in_segment, length, text). "\\N" is a line break.
SEGMENTS = [
    dict(name="title", kind="card", dur=6.0, caps=[]),   # text drawn in title_events()
    dict(name="squad", kind="clip", src=NOVOICE / "MomentsclipfromNov2720265.mp4",
         start=64.0, dur=14.0, caps=[
             (0.3, 6.7, "The host and a partner share one XCOM squad over the network.\\N"
                        "FRIENDLY ACTION means the other player is acting."),
             (7.2, 6.5, "The CO-OP: SQUAD screen sets which soldiers each player controls."),
         ]),
    dict(name="sbs", kind="sbs", start=164.8, dur=25.0, caps=[
             (0.3, 7.7, "Same mission on two PCs: the host on the left, the partner on the right."),
             (8.5, 8.0, "Each player has their own camera and their own soldiers."),
             (17.0, 7.8, "Actions from either player play out on both screens."),
         ]),
    dict(name="reaper", kind="clip", src=NOVOICE / "MomentsclipfromNov252026.mp4",
         start=125.0, dur=12.0, caps=[
             (0.3, 11.4, "When the host's soldiers are done it is the partner's turn.\\N"
                         "Their moves play out live on the host's screen."),
         ]),
    dict(name="haven", kind="clip", src=NOVOICE / "MomentsclipfromNov2720267.mp4",
         start=64.0, dur=14.0, caps=[
             (0.3, 5.2, "A Haven retaliation mission: the partner's action\\N"
                        "plays out on the host's screen."),
             (5.8, 7.9, "Then the host's soldier takes a move."),
         ]),
    dict(name="hunter", kind="clip", src=NOVOICE / "MomentsclipfromNov2720266.mp4",
         start=130.0, dur=14.0, caps=[
             (0.3, 13.4, "The partner's soldier defeats the Hunter, a Chosen, in the host's mission."),
         ]),
    dict(name="end", kind="card", dur=13.0, caps=[]),    # text drawn in end_events()
]


def run(cmd):
    print(">", " ".join(str(c) for c in cmd)[:200], flush=True)
    subprocess.run([str(c) for c in cmd], check=True)


def probe_duration(path):
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration",
         "-of", "json", str(path)], check=True, capture_output=True, text=True).stdout
    return float(json.loads(out)["format"]["duration"])


def audio_filter(dur):
    # even loudness, 20 ms fades at the cut so it does not click
    return ("loudnorm=I=-18:TP=-2:LRA=11,aresample=48000,"
            f"afade=t=in:d=0.02,afade=t=out:st={dur - 0.02:.3f}:d=0.02")


ENC = ["-r", str(FPS), "-pix_fmt", "yuv420p", "-c:v", "libx264", "-crf", "18",
       "-preset", "medium", "-c:a", "aac", "-b:a", "160k", "-ar", "48000", "-ac", "2"]


def make_card(seg, out):
    d = seg["dur"]
    run(["ffmpeg", "-v", "error", "-y",
         "-f", "lavfi", "-i", f"color=c={BG}:s={W}x{H}:r={FPS}:d={d}",
         "-f", "lavfi", "-i", "anullsrc=r=48000:cl=stereo",
         "-t", d, *ENC, out])


def make_clip(seg, out):
    d = seg["dur"]
    # 90% size, picture at the top, black band at the bottom for the captions
    vf = (f"fps={FPS},scale=1728:972,"
          f"pad={W}:{H}:96:0:color={BG}")
    run(["ffmpeg", "-v", "error", "-y", "-ss", seg["start"], "-t", d, "-i", seg["src"],
         "-vf", vf, "-af", audio_filter(d), *ENC, out])


def make_sbs(seg, out):
    d = seg["dur"]
    pstart = seg["start"] + PARTNER_OFFSET
    fc = (f"[0:v]fps={FPS},scale=950:534[a];[1:v]fps={FPS},scale=950:534[b];"
          f"color=c={BG}:s={W}x{H}:r={FPS},format=yuv420p[bg];"
          f"[bg][a]overlay=8:235:shortest=1[t];[t][b]overlay=962:235:shortest=1[v]")
    run(["ffmpeg", "-v", "error", "-y",
         "-ss", seg["start"], "-t", d, "-i", HOST_SBS,
         "-ss", f"{pstart:.3f}", "-t", d, "-i", PARTNER_REC,
         "-filter_complex", fc, "-map", "[v]", "-map", "1:a",
         "-af", audio_filter(d), "-t", d, *ENC, out])


# ---- captions (ASS) ----------------------------------------------------

def ts(t):
    cs = int(round(t * 100))
    h, rem = divmod(cs, 360000)
    m, rem = divmod(rem, 6000)
    s, c = divmod(rem, 100)
    return f"{h}:{m:02d}:{s:02d}.{c:02d}"


ASS_HEAD = f"""[Script Info]
ScriptType: v4.00+
PlayResX: {W}
PlayResY: {H}
WrapStyle: 0

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Cap,Segoe UI,38,&H00FFFFFF,&H000000FF,&H00000000,&H00000000,0,0,0,0,100,100,0,0,1,2,0,2,110,110,22,1
Style: Title,Segoe UI,104,&H00FFFFFF,&H000000FF,&H00000000,&H00000000,-1,0,0,0,100,100,0,0,1,0,0,5,80,80,0,1
Style: Sub,Segoe UI,46,&H00E6D9C8,&H000000FF,&H00000000,&H00000000,0,0,0,0,100,100,0,0,1,0,0,5,160,160,0,1
Style: Fine,Segoe UI,32,&H00B4A99A,&H000000FF,&H00000000,&H00000000,0,0,0,0,100,100,0,0,1,0,0,5,160,160,0,1
Style: Head,Segoe UI,44,&H00FFFFFF,&H000000FF,&H00000000,&H00000000,-1,0,0,0,100,100,0,0,1,0,0,5,80,80,0,1
Style: Body,Segoe UI,40,&H00F0E8DC,&H000000FF,&H00000000,&H00000000,0,0,0,0,100,100,0,0,1,0,0,8,230,230,0,1
Style: Label,Segoe UI,36,&H00FFFFFF,&H000000FF,&H00000000,&H00000000,-1,0,0,0,100,100,0,0,1,0,0,5,10,10,0,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""


def ev(start, end, style, text, pos=None):
    tag = f"{{\\pos({pos[0]},{pos[1]})}}" if pos else ""
    return f"Dialogue: 0,{ts(start)},{ts(end)},{style},,0,0,0,,{tag}{text}\n"


def title_events(t0, d):
    return [
        ev(t0, t0 + d, "Title", "Fireteam: Networked Co-Op", (W // 2, 400)),
        ev(t0, t0 + d, "Sub", "Two players, one squad, one XCOM 2: War of the Chosen mission", (W // 2, 540)),
        ev(t0, t0 + d, "Fine",
           "Unofficial fan mod. Free. Not affiliated with or endorsed by Firaxis or 2K.", (W // 2, 700)),
    ]


def end_events(t0, d):
    lines = [
        ("Head", "How it works", 150),
        ("Body", "The host runs the campaign and the mission. The partner joins by Steam invite or "
                 "direct IP and follows live; the partner's actions are sent to the host, "
                 "which applies them to the game.", 215),
        ("Head", "Status", 440),
        ("Body", "A free mod, release 1.1.0, game build 8270065. Tested between two PCs, "
                 "including over Steam. The footage in this video is from earlier 0.8 to 0.9 test builds.", 505),
        ("Head", "Limits", 730),
        ("Body", "Two players only. The host's campaign only. Both PCs need the same mods. "
                 "The partner's screen can lag on big enemy turns.", 795),
    ]
    out = []
    for style, text, y in lines:
        out.append(ev(t0, t0 + d, style, text, (W // 2, y)))
    return out


def build_ass(timeline):
    events = []
    for seg, t0 in timeline:
        d = seg["dur_actual"]
        if seg["name"] == "title":
            events += title_events(t0, d)
        elif seg["name"] == "end":
            events += end_events(t0, d)
        for off, length, text in seg["caps"]:
            events.append(ev(t0 + off, t0 + off + length, "Cap", text))
        if seg["kind"] == "sbs":
            events.append(ev(t0, t0 + d, "Label", "HOST", (8 + 475, 195)))
            events.append(ev(t0, t0 + d, "Label", "PARTNER", (962 + 475, 195)))
    return ASS_HEAD + "".join(events)


def main():
    for p in (HOST_SBS, PARTNER_REC):
        if not p.exists():
            sys.exit(f"missing raw footage: {p}")
    BUILD.mkdir(parents=True, exist_ok=True)

    parts = []
    for i, seg in enumerate(SEGMENTS):
        out = BUILD / f"seg{i:02d}-{seg['name']}.mp4"
        if seg["kind"] == "card":
            make_card(seg, out)
        elif seg["kind"] == "clip":
            if not seg["src"].exists():
                sys.exit(f"missing raw footage: {seg['src']}")
            make_clip(seg, out)
        else:
            make_sbs(seg, out)
        seg["dur_actual"] = probe_duration(out)
        parts.append(out)

    timeline, t = [], 0.0
    for seg in SEGMENTS:
        timeline.append((seg, t))
        t += seg["dur_actual"]

    (BUILD / "captions.ass").write_text(build_ass(timeline), encoding="utf-8")
    (BUILD / "list.txt").write_text(
        "".join(f"file '{p.name}'\n" for p in parts), encoding="utf-8")

    joined = BUILD / "joined.mp4"
    run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0",
         "-i", BUILD / "list.txt", "-c", "copy", joined])

    # burn captions; run in BUILD so the filter path stays simple
    subprocess.run(
        ["ffmpeg", "-v", "error", "-y", "-i", "joined.mp4",
         "-vf", "subtitles=captions.ass:fontsdir=C\\\\:/Windows/Fonts",
         "-c:v", "libx264", "-crf", "20", "-preset", "medium", "-pix_fmt", "yuv420p",
         "-c:a", "copy", "-movflags", "+faststart", str(OUT)],
        check=True, cwd=BUILD)

    dur = probe_duration(OUT)
    size_mb = OUT.stat().st_size / 1e6
    print(f"\n{OUT.name}: {dur:.1f} s, {size_mb:.1f} MB")
    if not (MIN_S <= dur <= MAX_S):
        sys.exit(f"FAIL: length {dur:.1f} s is outside {MIN_S:.0f}-{MAX_S:.0f} s")
    if size_mb > 95:
        sys.exit(f"FAIL: {size_mb:.1f} MB is too close to GitHub's 100 MB limit")
    print("OK: length and size within limits")


if __name__ == "__main__":
    main()
