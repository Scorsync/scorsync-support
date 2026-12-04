#!/usr/bin/env bash
# Fails unless every file changed vs origin/$1 is machine-made media:
#  - under .doc-sync/media/, or
#  - an .mdx under src/content/docs/ whose changed lines are only
#    `import SupportVideo from ...` or a single-line `<SupportVideo ... />`.
set -euo pipefail

BASE="${1:?usage: media-pr-guard.sh <base-branch>}"
range="origin/$BASE...HEAD"
bad=0

while IFS= read -r f; do
  [ -z "$f" ] && continue
  case "$f" in
    .doc-sync/media/*) continue ;;
    src/content/docs/*.mdx)
      while IFS= read -r line; do
        # file headers only: a removed body line can also start with "---" (frontmatter)
        [[ "$line" =~ ^(\+\+\+|---)\ (a/|b/|/dev/null) ]] && continue
        case "$line" in [+-]*) ;; *) continue ;; esac
        body="${line:1}"
        [[ "$body" =~ ^[[:space:]]*$ ]] && continue
        if [[ "$body" =~ ^import[[:space:]]+SupportVideo[[:space:]]+from[[:space:]] ]] \
          || [[ "$body" =~ ^[[:space:]]*\<SupportVideo[[:space:]].*/\>[[:space:]]*$ ]]; then
          continue
        fi
        echo "media-pr-guard: disallowed change in $f: $line" >&2
        bad=1
      done < <(git diff -U0 "$range" -- "$f")
      ;;
    *)
      echo "media-pr-guard: disallowed file: $f" >&2
      bad=1
      ;;
  esac
done < <(git diff --name-only "$range")

exit "$bad"
