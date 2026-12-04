import json, re, sys

BLOCKED_CMDS = re.compile(
    r"(^|[;&|]\s*)(git|curl|wget|iwr|irm|invoke-webrequest|invoke-restmethod|"
    r"npm\s+(install|i|add|ci)|npx|pip3?\s+install|py(thon3?)?\s+-m\s+pip\s+install|"
    r"winget\s+install)\b",
    re.IGNORECASE,
)
BLOCKED_PATHS = (
    "agents.md", "claude.md", ".gitignore", ".claude/", ".agents/", ".codex/",
    "tool-log/", "tools/log-tool-call.py", "tools/guard-codex.py",
    "artifact2/", "artifact3/", "artifact4/", "/.ssh/", "steam/config/",
)

data = json.loads(sys.stdin.buffer.read().decode("utf-8") or "{}")
tool = (data.get("tool_name") or "").lower()
inp = data.get("tool_input") or {}
cmd = str(inp.get("command") or "")
path = str(inp.get("file_path") or inp.get("path") or "").replace("\\", "/").lower()

if cmd and BLOCKED_CMDS.search(cmd):
    print("Blocked by guard-codex.py: disallowed command", file=sys.stderr)
    sys.exit(2)
if any(p in path for p in BLOCKED_PATHS) and not (tool == "read" and "tool-log/" in path):
    print(f"Blocked by guard-codex.py: protected path ({path})", file=sys.stderr)
    sys.exit(2)