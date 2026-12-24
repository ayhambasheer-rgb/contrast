#!/usr/bin/env python3
"""Copies the compile-checked snippets from test/skill_recipes_test.dart
into SKILL.md.

Every ```dart block in SKILL.md is preceded by `<!-- snippet: id -->`; its
body is replaced by the code between `// skill:begin id` and
`// skill:end id` in the test (regions with the same id are joined with a
blank line). test/skill_recipes_test.dart fails if the two drift.

Usage: python3 tool/sync_skill_snippets.py   (from the repository root)
"""

import re
import sys
import textwrap
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TEST = ROOT / "test" / "skill_recipes_test.dart"
SKILL = ROOT / "SKILL.md"


def regions() -> dict[str, str]:
    out: dict[str, list[list[str]]] = {}
    current: list[str] | None = None
    for line in TEST.read_text().splitlines():
        begin = re.match(r"^\s*// skill:begin ([\w-]+)$", line)
        if begin:
            current = []
            out.setdefault(begin.group(1), []).append(current)
            continue
        if re.match(r"^\s*// skill:end ", line):
            current = None
            continue
        if current is not None:
            current.append(line)
    return {
        k: "\n\n".join(textwrap.dedent("\n".join(part)).strip("\n") for part in v)
        for k, v in out.items()
    }


def main() -> int:
    code = regions()
    md = SKILL.read_text()
    missing: list[str] = []

    def replace(m: re.Match[str]) -> str:
        sid = m.group(1)
        if sid not in code:
            missing.append(sid)
            return m.group(0)
        return f"<!-- snippet: {sid} -->\n```dart\n{code[sid]}\n```"

    md = re.sub(r"<!-- snippet: ([\w-]+) -->\n```dart\n[\s\S]*?\n?```", replace, md)
    SKILL.write_text(md)
    used = set(re.findall(r"<!-- snippet: ([\w-]+) -->", md))
    unused = sorted(set(code) - used)
    if missing:
        print("No region in the test for:", ", ".join(missing))
    if unused:
        print("Regions not used in SKILL.md:", ", ".join(unused))
    return 1 if missing or unused else 0


if __name__ == "__main__":
    sys.exit(main())
