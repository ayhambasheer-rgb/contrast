---
name: contrast-design-system
description: Pointer to the Contrast Flutter design-system skill. Use when building or reviewing Flutter UI in an app that depends on `contrast` and the full skill is not installed — read the canonical skill linked below.
---

# Contrast design system — skill moved

The Contrast skill now ships inside the **Contrast Claude Code plugin**, with progressive disclosure (a lean core plus references), a guardrail hook, commands and a reviewer agent. This file is only a pointer, so there is one source of truth.

**Install (recommended):**

```text
/plugin marketplace add ayhambasheer-rgb/contrast
/plugin install contrast@contrast
```

**Canonical skill:** [`plugin/skills/contrast-design-system/SKILL.md`](https://github.com/ayhambasheer-rgb/contrast/blob/main/plugin/skills/contrast-design-system/SKILL.md) and its [`references/`](https://github.com/ayhambasheer-rgb/contrast/tree/main/plugin/skills/contrast-design-system/references) (templates, recipes, RTL/Arabic, theming, anti-patterns, troubleshooting, GUIDELINES, TOKENS, COMPONENTS).

**Without the plugin:** copy that whole directory to `.claude/skills/contrast-design-system/` in a project (or `~/.claude/skills/` for every project):

```sh
git clone --depth 1 https://github.com/ayhambasheer-rgb/contrast.git /tmp/contrast
mkdir -p .claude/skills
cp -R /tmp/contrast/plugin/skills/contrast-design-system .claude/skills/
```

If you are an agent reading this file directly: fetch the canonical SKILL.md above and follow it; open a reference only when the task needs it.
