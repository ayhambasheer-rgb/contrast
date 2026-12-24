#!/bin/sh
# Contrast guardrail hook — runs `contrast:check` on a .dart file after
# Claude writes or edits it (PostToolUse on Write|Edit|MultiEdit) and feeds
# the findings back so Claude fixes them.
#
# Silent no-op unless: the file is a .dart source (not a test, generated or
# build file), it sits in a Dart/Flutter project whose pubspec depends on
# `contrast` (or is Contrast itself), the dependency is resolved
# (`flutter pub get` has run) and `dart` is on PATH.
#
# Output (per the Claude Code hooks reference):
#   errors        -> findings on stderr, exit 2 (Claude sees them)
#   warnings only -> JSON hookSpecificOutput.additionalContext, exit 0
#   clean         -> nothing, exit 0
#
# Disable: set CONTRAST_HOOK=off (e.g. "env": {"CONTRAST_HOOK": "off"} in
# .claude/settings.json), or `/plugin disable contrast@contrast`.
# CONTRAST_HOOK=errors reports errors only.

mode=${CONTRAST_HOOK:-on}
[ "$mode" = "off" ] && exit 0

input=$(cat)

# tool_input.file_path: the first "file_path" key in the payload.
case "$input" in
  *'"file_path"'*) ;;
  *) exit 0 ;;
esac
rest=${input#*\"file_path\"}
rest=${rest#*\"}
file=${rest%%\"*}

case "$file" in
  *.dart) ;;
  *) exit 0 ;;
esac
case "$file" in
  *.g.dart | *.freezed.dart | *.mocks.dart | *_test.dart) exit 0 ;;
  */test/* | */integration_test/* | */build/* | */.dart_tool/*) exit 0 ;;
esac
[ -f "$file" ] || exit 0
command -v dart >/dev/null 2>&1 || exit 0

# Project root: nearest directory with a pubspec.yaml.
dir=$(cd "$(dirname "$file")" 2>/dev/null && pwd -P) || exit 0
while [ "$dir" != "/" ] && [ ! -f "$dir/pubspec.yaml" ]; do
  dir=$(dirname "$dir")
done
[ -f "$dir/pubspec.yaml" ] || exit 0
root=$dir

# Where is the checker?
if grep -Eq '^name:[[:space:]]*contrast[[:space:]]*$' "$root/pubspec.yaml"; then
  pkg=$root
elif grep -Eq '^[[:space:]]+contrast:' "$root/pubspec.yaml"; then
  config="$root/.dart_tool/package_config.json"
  [ -f "$config" ] || exit 0
  uri=$(awk '
    /"name"[[:space:]]*:[[:space:]]*"contrast"/ { found = 1 }
    found && /"rootUri"/ {
      sub(/.*"rootUri"[[:space:]]*:[[:space:]]*"/, ""); sub(/".*/, ""); print; exit
    }' "$config")
  [ -n "$uri" ] || exit 0
  case "$uri" in
    file://*) pkg=${uri#file://} ;;
    /*) pkg=$uri ;;
    *) pkg="$root/.dart_tool/$uri" ;;
  esac
  pkg=$(printf '%s' "$pkg" | sed 's/%20/ /g')
else
  exit 0
fi
checker="$pkg/bin/check.dart"
lib="$pkg/lib/src/check/checker.dart"
[ -f "$checker" ] && [ -f "$lib" ] || exit 0

# Cache a kernel snapshot of the checker (about 0.1 s per run instead of 0.5).
cache=${CLAUDE_PLUGIN_DATA:-${XDG_CACHE_HOME:-$HOME/.cache}/contrast}
key=$(cat "$checker" "$lib" | cksum | tr -s ' ' '-')
snap="$cache/check-$key.dill"
if [ ! -f "$snap" ]; then
  mkdir -p "$cache" 2>/dev/null &&
    dart compile kernel "$checker" -o "$snap.$$" >/dev/null 2>&1 &&
    mv "$snap.$$" "$snap"
  rm -f "$snap.$$" 2>/dev/null
fi

rel=${file#"$root"/}
flags=
[ "$mode" = "errors" ] && flags=--no-warnings
run() {
  (cd "$root" && dart "$1" $flags "$rel" 2>/dev/null)
}
out=
status=255
if [ -f "$snap" ]; then
  out=$(run "$snap")
  status=$?
fi
if [ "$status" -gt 1 ]; then
  # No snapshot, or it was built by another SDK: run from source.
  rm -f "$snap" 2>/dev/null
  out=$(run "$checker")
  status=$?
fi
[ "$status" -gt 1 ] && exit 0 # checker unavailable: never block on tooling

case "$out" in
  *' error '* | *' warning '*) ;;
  *) exit 0 ;;
esac

advice="Each finding names the Contrast token or component that fixes it; rule details are in the contrast-design-system skill (references/anti-patterns.md). A rule that truly does not apply takes '// contrast-ignore: <rule-id> — <reason>'."

if [ "$status" -eq 1 ]; then
  printf 'Contrast check: %s breaks Contrast design-system rules. %s\n\n%s\n' \
    "$rel" "$advice" "$out" >&2
  exit 2
fi
header="Contrast check: $rel has Contrast design-system warnings. $advice"

# Warnings only: add context without flagging an error.
json=$(printf '%s\n\n%s' "$header" "$out" | awk '
  BEGIN { ORS = "" }
  {
    gsub(/\\/, "\\\\"); gsub(/"/, "\\\""); gsub(/\t/, "\\t")
    if (NR > 1) print "\\n"
    print
  }')
printf '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"%s"}}\n' "$json"
exit 0
