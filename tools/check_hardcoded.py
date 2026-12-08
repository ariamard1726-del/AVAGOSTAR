#!/usr/bin/env python3
"""Check for hardcoded UI strings in app/src/main/**/*.kt."""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC_DIR = ROOT / "app" / "src" / "main" / "java"
ALLOWLIST_PATH = ROOT / "tools" / "hardcoded_allowlist.txt"

PATTERN = re.compile(
    r'(?:Text\s*\(|(?:title|label|contentDescription)\s*=|Toast\.makeText\s*\([^,]+,)\s*"([^"\\]*(?:\\.[^"\\]*)*)"'
)
HAS_LETTERS = re.compile(r"[A-Za-z\u0600-\u06FF]")


def load_allowlist() -> set[str]:
    if not ALLOWLIST_PATH.exists():
        return set()
    return {
        line.strip()
        for line in ALLOWLIST_PATH.read_text(encoding="utf-8").splitlines()
        if line.strip() and not line.strip().startswith("#")
    }


def main() -> int:
    allowlist = load_allowlist()
    violations: list[tuple[str, int, str]] = []

    for kt_file in sorted(SRC_DIR.rglob("*.kt")):
        rel = kt_file.relative_to(ROOT).as_posix()
        for lineno, line in enumerate(kt_file.read_text(encoding="utf-8").splitlines(), start=1):
            if "rememberInfiniteTransition" in line or "animateFloat" in line or "animateColor" in line:
                continue
            for m in PATTERN.finditer(line):
                val = m.group(1)
                stripped = re.sub(r"\$\{[^}]+\}|\$[A-Za-z_]\w*", "", val)
                if not HAS_LETTERS.search(stripped):
                    continue
                if val in allowlist or val.strip() in allowlist:
                    continue
                violations.append((rel, lineno, val))

    if violations:
        print(f"ERROR: Found {len(violations)} hardcoded UI string(s):", file=sys.stderr)
        for rel, lineno, val in violations:
            print(f"  {rel}:{lineno}: \"{val}\"", file=sys.stderr)
        return 1

    print("OK: No disallowed hardcoded UI strings found.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
