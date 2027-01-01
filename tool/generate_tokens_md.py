#!/usr/bin/env python3
"""Regenerates docs/TOKENS.md from the token sources in lib/src/tokens.

Run from the repository root after changing a token:
    python3 tool/generate_tokens_md.py
"""
import re

out = ["# Contrast tokens", "",
       "Every token, its value and its purpose. Generated from `lib/src/tokens` by "
       "`tool/generate_tokens_md.py` — do not edit by hand. Read tokens in code "
       "(`ContrastSpace.lg`, `context.colors.textPrimary`, `context.type.bodyLarge`); "
       "never copy the raw values into widgets.", ""]
total = 0


def doc_of(block):
    return " ".join(l.strip()[3:].strip() for l in block.strip().split("\n"))


def consts(path, cls, title, note=""):
    global total
    s = open(path).read()
    body = s[s.index(f"class {cls}"):]
    body = body[:body.find("\n}\n")]
    rows = []
    for m in re.finditer(r"((?:\s*///[^\n]*\n)+)\s*static const (?:\w+ )?(\w+) =\s*([^;]+);", body):
        name, val = m.group(2), " ".join(m.group(3).split())
        if name in ("all", "ramp") or val.startswith("{"):
            continue
        rows.append((name, val, doc_of(m.group(1))))
    out.extend([f"## {title}", ""])
    if note:
        out.extend([note, ""])
    out.extend(["| Token | Value | Use |", "|---|---|---|"])
    for n, v, d in rows:
        out.append(f"| `{cls}.{n}` | `{v}` | {d.replace('|', '/')} |")
    out.append("")
    total += len(rows)


consts("lib/src/tokens/colors.dart", "ContrastPalette", "Palette (raw)",
       "Raw values only. Components read the semantic roles below.")

s = open("lib/src/tokens/colors.dart").read()


def roles(name):
    i = s.index(f"static const ContrastColors {name} = ContrastColors(")
    return dict(re.findall(r"(\w+): ([^,\n]+),", s[i:s.index(");", i)]))


L, D = roles("light"), roles("dark")
docs = {m.group(2): doc_of(m.group(1)) for m in
        re.finditer(r"((?:\s*///[^\n]*\n)+)\s*final (?:Color|Brightness) (\w+);", s)}
hexmap = {m.group(1): "#" + m.group(2)[2:] for m in
          re.finditer(r"static const Color (\w+) = Color\(0x([0-9A-F]{8})\)", s)}


def show(v):
    v = v.strip()
    m = re.match(r"ContrastPalette\.(\w+)", v)
    if m:
        return f"{m.group(1)} {hexmap[m.group(1)]}"
    m = re.match(r"Color\(0x([0-9A-F]{2})([0-9A-F]{6})\)", v)
    if m:
        return f"#{m.group(2)} @ {round(int(m.group(1), 16) / 255 * 100)}%"
    return v


out += ["## Colour roles", "",
        "Semantic roles read by every component through `context.colors`. "
        "Light and dark are generated from the same roles.", "",
        "| Role | Light | Dark | Use |", "|---|---|---|---|"]
n = 0
for k in L:
    if k == "brightness":
        continue
    out.append(f"| `{k}` | `{show(L[k])}` | `{show(D[k])}` | {docs.get(k, '')} |")
    n += 1
out.append("")
total += n


def lin(h):
    v = int(h, 16) / 255
    return v / 12.92 if v <= 0.03928 else ((v + 0.055) / 1.055) ** 2.4


def lum(h):
    return lin(h[1:3]) * 0.2126 + lin(h[3:5]) * 0.7152 + lin(h[5:7]) * 0.0722


def ratio(a, b):
    a, b = lum(a), lum(b)
    return (max(a, b) + .05) / (min(a, b) + .05)


def hx(d, k):
    return hexmap[re.match(r"ContrastPalette\.(\w+)", d[k].strip()).group(1)]


out += ["### Contrast pairs", "",
        "Measured WCAG ratios for every promised pair (text needs 4.5:1, UI strokes 3:1). "
        "The test suite fails if any pair drops below its minimum.", "",
        "| Pair | Light | Dark | Minimum |", "|---|---|---|---|"]
for name, f, b, mn in re.findall(r"ContrastPair\(\s*'([^']+)',\s*(\w+),\s*(\w+),\s*([\d.]+),?\s*\)", s):
    out.append(f"| {name} | {ratio(hx(L, f), hx(L, b)):.2f}:1 | {ratio(hx(D, f), hx(D, b)):.2f}:1 | {mn}:1 |")
out.append("")

t = open("lib/src/tokens/typography.dart").read()
out += ["## Typography", "",
        "System font by default; `ContrastTypography.withFamily(family, fallback: [...])` swaps "
        "the family and keeps the scale.", "",
        "| Role | Size | Weight | Line height | Letter spacing | Use |", "|---|---|---|---|---|---|"]
wmap = {"regular": 400, "medium": 500, "semibold": 600, "bold": 700}
tdocs = {m.group(2): doc_of(m.group(1)) for m in
         re.finditer(r"((?:\s*///[^\n]*\n)+)\s*final TextStyle (\w+);", t)}
n = 0
for m in re.finditer(r"(\w+): s\((\d+), (\d+), ContrastWeight\.(\w+)\)", t):
    role, size, line, w = m.groups()
    out.append(f"| `{role}` | {size} | {wmap[w]} | {line} ({int(line) / int(size):.2f}) | 0 | "
               f"{tdocs.get(role, '').split(' — ')[-1]} |")
    n += 1
out.append("")
total += n

consts("lib/src/tokens/typography.dart", "ContrastWeight", "Font weights")
consts("lib/src/tokens/typography.dart", "ContrastLeading", "Line heights")
consts("lib/src/tokens/spacing.dart", "ContrastSpace", "Spacing", "4/8 grid.")
consts("lib/src/tokens/radius.dart", "ContrastRadius", "Radius",
       "Pills for controls (`control` = full), rounded rectangles for containers. Components use "
       "the semantic radii (`control`, `field`, `card`, `container`, `dialog`, `toast`, `tooltip`, "
       "`media`, `menu`); the raw steps exist for the scale.")
consts("lib/src/tokens/radius.dart", "ContrastShape", "Shape",
       "Shapes built from the radii, for `shape:` parameters and focus rings.")
consts("lib/src/tokens/stroke.dart", "ContrastStroke", "Stroke")
consts("lib/src/tokens/size.dart", "ContrastSize", "Size")
consts("lib/src/tokens/elevation.dart", "ContrastElevation", "Elevation",
       "Plus `floatingShadow(colors)` (one soft shadow in light, none in dark) and "
       "`floatingBorder(colors)` (a `borderSubtle` outline in dark).")
consts("lib/src/tokens/motion.dart", "ContrastMotion", "Motion",
       "Always wrap durations in `ContrastMotion.of(context, duration)`; it returns zero when "
       "reduce motion is on. `ContrastMotion.spring` (a `SpringDescription`, 300ms, no bounce) moves "
       "marks between places; use it through `ContrastSpringBuilder`.")
consts("lib/src/tokens/opacity.dart", "ContrastOpacity", "Opacity")

out += ["## Total", "",
        f"**{total} tokens** (each light/dark role counted once; includes convenience constants "
        "such as gap widgets and `BorderRadius` presets).", ""]
open("docs/TOKENS.md", "w").write("\n".join(out))
print(f"docs/TOKENS.md: {total} tokens")
