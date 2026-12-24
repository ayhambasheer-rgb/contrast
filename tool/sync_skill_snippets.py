#!/usr/bin/env python3
"""Keeps the Claude Code skill in plugin/skills/ in step with the sources.

1. Copies the compile-checked snippets from test/skill_recipes_test.dart into
   the skill's Markdown. Every ```dart block in a skill file is preceded by
   `<!-- snippet: id -->`; its body is replaced by the code between
   `// skill:begin id` and `// skill:end id` in the test (regions with the
   same id are joined with a blank line). Each id is used exactly once across
   all skill files.
2. Copies docs/GUIDELINES.md, docs/TOKENS.md and docs/COMPONENTS.md into the
   skill's references/ (the plugin is installed on its own, so it ships
   copies; docs/ stays the single source).

test/skill_recipes_test.dart fails if either drifts.

Usage: python3 tool/sync_skill_snippets.py   (from the repository root)
"""

import re
import shutil
import sys
import textwrap
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TEST = ROOT / "test" / "skill_recipes_test.dart"
SKILLS = ROOT / "plugin" / "skills"
REFS = SKILLS / "contrast-design-system" / "references"
COPIED_DOCS = ["GUIDELINES.md", "TOKENS.md", "COMPONENTS.md"]


def skill_files() -> list[Path]:
    """Markdown files whose ```dart blocks must be checked snippets."""
    copies = {REFS / name for name in COPIED_DOCS}
    files = [p for p in sorted(SKILLS.rglob("*.md")) if p not in copies]
    files += sorted((ROOT / "plugin" / "agents").glob("*.md"))
    return files + [ROOT / "SKILL.md"]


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
    for name in COPIED_DOCS:
        shutil.copyfile(ROOT / "docs" / name, REFS / name)

    code = regions()
    missing: list[str] = []
    used: dict[str, list[str]] = {}

    for path in skill_files():
        md = path.read_text()

        def replace(m: re.Match[str]) -> str:
            sid = m.group(1)
            if sid not in code:
                missing.append(f"{sid} ({path.relative_to(ROOT)})")
                return m.group(0)
            return f"<!-- snippet: {sid} -->\n```dart\n{code[sid]}\n```"

        new = re.sub(r"<!-- snippet: ([\w-]+) -->\n```dart\n[\s\S]*?\n?```", replace, md)
        if new != md:
            path.write_text(new)
        for sid in re.findall(r"<!-- snippet: ([\w-]+) -->", new):
            used.setdefault(sid, []).append(str(path.relative_to(ROOT)))

    unused = sorted(set(code) - set(used))
    twice = {k: v for k, v in used.items() if len(v) > 1}
    if missing:
        print("No region in the test for:", ", ".join(missing))
    if unused:
        print("Regions not used in the skill:", ", ".join(unused))
    if twice:
        print("Snippets used more than once:", twice)
    return 1 if missing or unused or twice else 0


if __name__ == "__main__":
    sys.exit(main())
