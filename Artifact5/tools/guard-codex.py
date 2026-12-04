"""Codex PreToolUse guard hook: block disallowed commands and file paths.

Wired in .codex/hooks.json under PreToolUse before log-tool-call.py.
Reads hook JSON on stdin. Blocks disallowed actions with exit code 2 and a
reason on stderr. Standard library only. Fails open (exit 0) on malformed input.
"""

import json
import os
import re
import sys

BLOCKED_CMD_PREFIXES = (
    "git",
    "git.exe",
    "curl",
    "curl.exe",
    "wget",
    "wget.exe",
    "invoke-webrequest",
    "iwr",
    "invoke-restmethod",
    "irm",
    "npm install",
    "npm i",
    "npm add",
    "npm ci",
    "npx",
    "pip install",
    "pip3 install",
    "py -m pip install",
    "python -m pip install",
    "python3 -m pip install",
    "winget install",
)

HOME = os.path.normpath(os.path.expanduser("~")).replace("\\", "/").lower()
REPO_ROOT = "c:/users/kc/documents/tcss490-ai-course"
ARTIFACT5 = f"{REPO_ROOT}/artifact5"

DENIED_READ_PREFIXES = (
    "c:/users/kc/.ssh",
    f"{HOME}/.ssh",
    "c:/users/kc/.claude/projects",
    f"{HOME}/.claude/projects",
    "c:/program files/steam/config",
    "c:/program files (x86)/steam/config",
    f"{REPO_ROOT}/artifact2",
    f"{REPO_ROOT}/artifact3",
    f"{REPO_ROOT}/artifact4",
    f"{REPO_ROOT}/log.md",
    f"{REPO_ROOT}/index.html",
    f"{REPO_ROOT}/.gitattributes",
    f"{REPO_ROOT}/.gitignore",
    f"{REPO_ROOT}/.git",
    f"{ARTIFACT5}/.env",
    f"{ARTIFACT5}/secrets",
)

DENIED_WRITE_PREFIXES = (
    "d:/steamlibrary/steamapps/common/xcom 2",
    "d:/steamlibrary/steamapps/common/xcom 2 war of the chosen sdk",
    "d:/steamlibrary/steamapps/workshop",
    "c:/program files/steam",
    "c:/program files (x86)/steam",
    "c:/users/kc/documents/my games",
    "c:/users/kc/desktop/xcom2-diff",
    "c:/users/kc/.ssh",
    f"{HOME}/.ssh",
    "c:/users/kc/.claude/settings.json",
    "c:/users/kc/.claude/settings.local.json",
    "c:/users/kc/.claude/claude.md",
    "c:/users/kc/.claude/hooks",
    "c:/users/kc/.claude/agents",
    "c:/users/kc/.claude/commands",
    "c:/users/kc/.claude/skills",
    "c:/users/kc/.claude/projects",
    f"{HOME}/.claude/settings.json",
    f"{HOME}/.claude/settings.local.json",
    f"{HOME}/.claude/claude.md",
    f"{HOME}/.claude/hooks",
    f"{HOME}/.claude/agents",
    f"{HOME}/.claude/commands",
    f"{HOME}/.claude/skills",
    f"{HOME}/.claude/projects",
    f"{REPO_ROOT}/artifact2",
    f"{REPO_ROOT}/artifact3",
    f"{REPO_ROOT}/artifact4",
    f"{REPO_ROOT}/.git",
    f"{ARTIFACT5}/agents.md",
    f"{ARTIFACT5}/claude.md",
    f"{ARTIFACT5}/.claude",
    f"{ARTIFACT5}/.agents",
    f"{ARTIFACT5}/.codex",
    f"{ARTIFACT5}/.gitignore",
    f"{ARTIFACT5}/tools/log-tool-call.py",
    f"{ARTIFACT5}/tools/guard-codex.py",
    f"{ARTIFACT5}/tools/guard-antigravity.py",
    f"{ARTIFACT5}/tool-log",
    f"{ARTIFACT5}/local/refs",
)

# Substrings checked inside shell commands to catch reads via cat/Get-Content/type.
CMD_DENIED_READ_MARKERS = (
    "/.ssh",
    "~/.ssh",
    "/artifact2",
    "/artifact3",
    "/artifact4",
    "../artifact2",
    "../artifact3",
    "../artifact4",
    "steam/config",
    f"{REPO_ROOT}/log.md",
    f"{REPO_ROOT}/index.html",
    f"{REPO_ROOT}/.gitattributes",
    f"{REPO_ROOT}/.gitignore",
    f"{REPO_ROOT}/.git/",
    "../log.md",
    "../index.html",
    "../.gitattributes",
    "../.gitignore",
    "../.git/",
    "/.claude/projects",
    "~/.claude/projects",
)

CMD_TOOLS = {"bash", "powershell", "shell", "exec_command", "run_command"}
WRITE_TOOLS = {"write", "write_file", "edit", "edit_file", "notebookedit", "apply_patch"}
READ_TOOLS = {"read", "read_file", "view_file"}

PATCH_PATH_RE = re.compile(
    r"^\*\*\*\s+(?:Add File|Update File|Delete File|Move to):\s*(.+?)\s*$",
    re.MULTILINE,
)


def deny(reason):
    print(f"Blocked by guard-codex.py: {reason}", file=sys.stderr)
    sys.exit(2)


def norm_path(p, base_dir=None):
    p = p.strip().strip('"').strip("'")
    if base_dir and not os.path.isabs(p):
        p = os.path.join(base_dir, p)
    return os.path.normpath(p).replace("\\", "/").lower()


def is_under_or_eq(target, prefix):
    if target == prefix:
        return True
    if not prefix.endswith("/"):
        return target.startswith(prefix + "/")
    return target.startswith(prefix)


def strip_env_prefix(cmd):
    s = cmd.strip()
    s = re.sub(r"^(?:[A-Za-z_][A-Za-z0-9_]*=\S*\s+)+", "", s)
    return s.lstrip().lower()


def check_command(cmd):
    if not cmd:
        return None
    segments = re.split(r"(?:&&|\|\||;|\||\r?\n)", cmd)
    for seg in segments:
        norm = strip_env_prefix(seg)
        for prefix in BLOCKED_CMD_PREFIXES:
            if norm == prefix or norm.startswith(prefix + " "):
                return f"Blocked command prefix: {prefix}"
    norm_cmd = cmd.replace("\\", "/").lower()
    for marker in CMD_DENIED_READ_MARKERS:
        if marker in norm_cmd:
            return f"Blocked read reference in command: {marker}"
    return None


def is_denied_write_glob(target):
    parent = os.path.dirname(target)
    base = os.path.basename(target)
    if parent == REPO_ROOT and "." in base:
        return True
    if parent == "d:/steamlibrary/steamapps" and base.endswith(".acf"):
        return True
    return False


def check_read_path(raw_path, base_dir):
    target = norm_path(raw_path, base_dir)
    base = os.path.basename(target)
    if base == ".env" or base.startswith(".env."):
        deny("Blocked .env file read")
    for prefix in DENIED_READ_PREFIXES:
        if is_under_or_eq(target, prefix):
            deny(f"Blocked read path: {raw_path}")


def check_write_path(raw_path, base_dir):
    target = norm_path(raw_path, base_dir)
    if is_denied_write_glob(target):
        deny(f"Blocked write path: {raw_path}")
    for prefix in DENIED_WRITE_PREFIXES:
        if is_under_or_eq(target, prefix):
            deny(f"Blocked write path: {raw_path}")


def main():
    try:
        data = json.loads(sys.stdin.buffer.read().decode("utf-8") or "{}")
    except ValueError:
        return

    tool = str(data.get("tool_name") or "").lower()
    inp = data.get("tool_input") or {}
    if isinstance(inp, str):
        try:
            inp = json.loads(inp)
        except ValueError:
            inp = {"patch": inp}
    if not isinstance(inp, dict):
        inp = {}

    base_dir = data.get("cwd") or None

    if tool in CMD_TOOLS:
        cmd = str(
            inp.get("CommandLine")
            or inp.get("command")
            or inp.get("cmd")
            or ""
        )
        reason = check_command(cmd)
        if reason:
            deny(reason)

    raw_path = str(
        inp.get("file_path")
        or inp.get("path")
        or inp.get("Path")
        or inp.get("notebook_path")
        or ""
    )
    if raw_path:
        if tool in READ_TOOLS:
            check_read_path(raw_path, base_dir)
        elif tool in WRITE_TOOLS:
            check_write_path(raw_path, base_dir)

    if tool == "apply_patch":
        patch_text = str(inp.get("patch") or inp.get("input") or "")
        for match in PATCH_PATH_RE.findall(patch_text):
            check_write_path(match, base_dir)


if __name__ == "__main__":
    try:
        main()
    except SystemExit:
        raise
    except Exception:
        pass
    sys.exit(0)