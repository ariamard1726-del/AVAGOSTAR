#!/usr/bin/env python3
"""Verify that values/strings.xml and values-fa/strings.xml have identical string keys."""

import sys
import xml.etree.ElementTree as ET
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent / "app" / "src" / "main" / "res"
EN_PATH = BASE / "values" / "strings.xml"
FA_PATH = BASE / "values-fa" / "strings.xml"


def load_keys(path: Path) -> set[str]:
    if not path.exists():
        print(f"ERROR: Missing file {path}", file=sys.stderr)
        sys.exit(1)
    tree = ET.parse(path)
    root = tree.getroot()
    return {
        elem.attrib["name"]
        for elem in root.findall("string")
        if "name" in elem.attrib and elem.attrib.get("translatable", "true") != "false"
    }


def main() -> int:
    en_keys = load_keys(EN_PATH)
    fa_keys = load_keys(FA_PATH)

    missing_in_fa = sorted(en_keys - fa_keys)
    missing_in_en = sorted(fa_keys - en_keys)

    ok = True
    if missing_in_fa:
        ok = False
        print("ERROR: Keys in values/strings.xml missing from values-fa/strings.xml:", file=sys.stderr)
        for k in missing_in_fa:
            print(f"  - {k}", file=sys.stderr)
    if missing_in_en:
        ok = False
        print("ERROR: Keys in values-fa/strings.xml missing from values/strings.xml:", file=sys.stderr)
        for k in missing_in_en:
            print(f"  - {k}", file=sys.stderr)

    if ok:
        print(f"OK: {len(en_keys)} string keys match between English and Persian.")
        return 0
    return 1


if __name__ == "__main__":
    sys.exit(main())
