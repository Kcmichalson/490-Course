"""Claude Code hook: append one JSON line per tool event to tool-log/.

Wired in .claude/settings.json for PreToolUse ("requested"), PostToolUse
("ok"), PostToolUseFailure ("failed"), and PermissionDenied ("denied", auto
mode only). A "requested" line with no later line for the same tool_use_id
means the call never ran (denied in a permission dialog or blocked).

Reads the hook's JSON on stdin. Writes tool-log/YYYY-MM-DD.jsonl (local
date). A SessionStart hook writes a "session_start" line at the start of
each session. Never logs file contents
(Write/Edit bodies) or tool output. Truncates every field to 500
characters. Standard library only. Always exits 0, so it never blocks a call.
"""

import json
import os
import sys
from datetime import datetime, timezone

MAX = 500
STATUS = {
    "PreToolUse": "requested",
    "PostToolUse": "ok",
    "PostToolUseFailure": "failed",
    "PermissionDenied": "denied",
    "SessionStart": "session_start",
}
FILE_TOOLS = {"Read", "Write", "Edit", "NotebookEdit"}
# Input keys that carry file contents or edit bodies: never logged.
CONTENT_KEYS = {
    "content", "old_string", "new_string", "new_source", "edits", "widget_code",
    "patch", "CodeContent", "ReplacementContent",
}


def cut(value):
    s = value if isinstance(value, str) else json.dumps(value, ensure_ascii=False)
    return s if len(s) <= MAX else s[:MAX] + f"…[+{len(s) - MAX} chars]"


def summarize(tool, tool_input):
    if not isinstance(tool_input, dict):
        return {}
    if tool in ("Bash", "PowerShell"):
        return {"command": cut(tool_input.get("command", ""))}
    if tool == "run_command":
        return {"command": cut(tool_input.get("CommandLine", ""))}
    if tool in FILE_TOOLS or tool in ("read_file", "write_file", "edit_file"):
        return {"path": cut(tool_input.get("file_path") or tool_input.get("path") or tool_input.get("notebook_path") or "")}
    return {k: cut(v) for k, v in tool_input.items() if k not in CONTENT_KEYS}


def main():
    try:
        data = json.loads(sys.stdin.buffer.read().decode("utf-8") or "{}")
    except ValueError:
        data = {}
    agent = "claude"
    root_override = ""
    args = sys.argv[1:]
    for i, a in enumerate(args):
        if a == "--agent" and i + 1 < len(args):
            agent = args[i + 1]
        elif a == "--root" and i + 1 < len(args):
            root_override = args[i + 1]
    root = root_override or os.environ.get("CLAUDE_PROJECT_DIR") or data.get("cwd") or os.getcwd()
    log_dir = os.path.join(root, "tool-log")
    os.makedirs(log_dir, exist_ok=True)
    event = data.get("hook_event_name") or data.get("hookEventName") or ""
    tool = data.get("tool_name") or data.get("toolName") or ""
    tool_input = data.get("tool_input") or data.get("toolInput") or {}
    line = {
        "ts": datetime.now(timezone.utc).isoformat(timespec="milliseconds").replace("+00:00", "Z"),
        "agent": agent,
        "status": STATUS.get(event, event),
        "tool": tool,
        "tool_use_id": data.get("tool_use_id") or data.get("toolUseId") or "",
        "session_id": data.get("session_id") or data.get("sessionId") or "",
        "input": summarize(tool, tool_input),
    }
    if event == "PostToolUseFailure":
        line["error"] = cut(data.get("error", ""))
    if event == "PermissionDenied":
        line["reason"] = cut(data.get("reason", ""))
    if event == "SessionStart":
        line["source"] = data.get("source", "")  # startup, resume, clear, compact
    day = datetime.now().astimezone().strftime("%Y-%m-%d")  # local date
    with open(os.path.join(log_dir, f"{day}.jsonl"), "a", encoding="utf-8") as f:
        f.write(json.dumps(line, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    try:
        main()
    except Exception as err:  # a logging failure must never block a tool call
        print(f"tool-log hook: {err}", file=sys.stderr)
    sys.exit(0)
