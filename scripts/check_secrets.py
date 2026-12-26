#!/usr/bin/env python3
"""Check tracked files for common credentials without printing their values."""
import re
import subprocess
import sys
from pathlib import Path

PATTERNS = {
    "OpenAI/Anthropic API key": re.compile(r"\bsk-(?:proj-|ant-)?[A-Za-z0-9_-]{24,}\b"),
    "Google OAuth client secret": re.compile(r"\bGOCSPX-[A-Za-z0-9_-]{20,}\b"),
    "Google API key": re.compile(r"\bAIza[A-Za-z0-9_-]{35}\b"),
    "GitHub token": re.compile(r"\b(?:gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,})\b"),
    "Azure Speech key": re.compile(r"""\bAZURE_SPEECH_KEY\s*=\s*["']?[A-Za-z0-9]{32,}\b"""),
    "Private key": re.compile(r"-----BEGIN (?:[A-Z ]+ )?PRIVATE KEY-----"),
}
PASSWORD = re.compile(r"""\b(?:DB_PASSWORD|PGPASSWORD)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s;]+))""")
SAFE_PASSWORDS = ("your-", "example", "changeme", "<", "$", "[")
KEY_EXTENSIONS = {".pem", ".key", ".p8", ".p12", ".pfx"}


def check_path(path):
    name = Path(path).name
    if (name == ".env" or name.startswith(".env.") and name != ".env.example"
            or Path(name).suffix.lower() in KEY_EXTENSIONS
            or name == "credentials.json"
            or name.startswith("service-account") and name.endswith(".json")):
        return "Secret file"
    return None


def check_text(content):
    for number, line in enumerate(content.splitlines(), 1):
        for kind, pattern in PATTERNS.items():
            if pattern.search(line):
                yield number, kind
        for match in PASSWORD.finditer(line):
            value = next((group for group in match.groups() if group is not None), "")
            if value and not value.lower().startswith(SAFE_PASSWORDS):
                yield number, "Hardcoded database password"


def main():
    paths = subprocess.check_output(["git", "ls-files", "-z"]).decode().split("\0")
    failures = 0
    for path in filter(None, paths):
        kind = check_path(path)
        if kind:
            print(f"{path}: {kind}")
            failures += 1
        try:
            content = Path(path).read_text(encoding="utf-8")
        except (UnicodeDecodeError, FileNotFoundError, IsADirectoryError):
            continue
        for line, kind in check_text(content):
            print(f"{path}:{line}: {kind}")
            failures += 1
    if failures:
        print(f"Blocked {failures} potential secret(s). Rotate exposed credentials.")
        return 1
    print("No supported secret patterns found in tracked files.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
