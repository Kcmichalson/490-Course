"""Antigravity PreToolUse guard hook: block disallowed commands and file paths.

Wired in .agents/hooks.json under PreToolUse before log-tool-call.py.
Reads hook JSON on stdin. If a command or path matches a deny pattern,
prints a JSON denial object to stdout so Antigravity blocks the call
regardless of UI permission rules or approval mode. Standard library
only. Fails open (exit 0 with no output) on malformed input or errors.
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

CMD_TOOLS = {"bash", "powershell", "run_command", "runcommand"}
WRITE_TOOLS = {"write_file", "edit_file", "Write", "Edit", "NotebookEdit"}
READ_TOOLS = {"read_file", "Read"}


def norm_path(p, base_dir=None):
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
    return None


def is_denied_write_glob(target):
    parent = os.path.dirname(target)
    base = os.path.basename(target)
    # Edit(//c/Users/Kc/Documents/TCSS490-AI-Course/*.*)
    if parent == REPO_ROOT and "." in base:
        return True
    # Edit(//d/SteamLibrary/steamapps/*.acf)
    if parent == "d:/steamlibrary/steamapps" and base.endswith(".acf"):
        return True
    return False


def main():
    try:
        data = json.loads(sys.stdin.buffer.read().decode("utf-8") or "{}")
    except ValueError:
        return

    tool_call = data.get("toolCall") if isinstance(data.get("toolCall"), dict) else {}
    tool = data.get("tool_name") or data.get("toolName") or tool_call.get("name") or ""
    tool_input = data.get("tool_input") or data.get("toolInput") or tool_call.get("args") or {}
    if isinstance(tool_input, str):
        try:
            tool_input = json.loads(tool_input)
        except ValueError:
            tool_input = {}
    if not isinstance(tool_input, dict):
        tool_input = {}

    if str(tool).lower() in CMD_TOOLS:
        cmd = (
            tool_input.get("CommandLine")
            or tool_input.get("commandLine")
            or tool_input.get("command_line")
            or tool_input.get("command")
            or tool_input.get("cmd")
            or ""
        )
        reason = check_command(cmd)
        if reason:
            print(json.dumps({"decision": "deny", "reason": reason}))
            return

    raw_path = (
        tool_input.get("file_path")
        or tool_input.get("path")
        or tool_input.get("Path")
        or tool_input.get("notebook_path")
        or ""
    )
    if raw_path:
        base_dir = data.get("cwd") or None
        target = norm_path(raw_path, base_dir=base_dir)
        base = os.path.basename(target)
        if tool in READ_TOOLS:
            if base == ".env" or base.startswith(".env."):
                print(json.dumps({"decision": "deny", "reason": "Blocked .env file read"}))
                return
            for prefix in DENIED_READ_PREFIXES:
                if is_under_or_eq(target, prefix):
                    print(json.dumps({"decision": "deny", "reason": f"Blocked read path: {raw_path}"}))
                    return
        if tool in WRITE_TOOLS:
            if is_denied_write_glob(target):
                print(json.dumps({"decision": "deny", "reason": f"Blocked write path: {raw_path}"}))
                return
            for prefix in DENIED_WRITE_PREFIXES:
                if is_under_or_eq(target, prefix):
                    print(json.dumps({"decision": "deny", "reason": f"Blocked write path: {raw_path}"}))
                    return


if __name__ == "__main__":
    try:
        main()
    except Exception:
        pass
    sys.exit(0)