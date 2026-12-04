#!/usr/bin/env bash
# Self-test: builds a throwaway repo and checks the guard passes/fails correctly.
set -euo pipefail
guard="$(cd "$(dirname "$0")" && pwd)/media-pr-guard.sh"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
git init -q -b main . && git config user.email t@t && git config user.name t
mkdir -p src/content/docs .doc-sync/media
printf -- '---\ntitle: A\n---\n\n# Page\n\nText\n' > src/content/docs/a.mdx
echo x > other.txt
git add -A && git commit -qm base
git update-ref refs/remotes/origin/main HEAD

fails=0
expect() { # name want(0|1) 
  local rc=0; bash "$guard" main >/dev/null 2>&1 || rc=$?
  if { [ "$2" = 0 ] && [ $rc -eq 0 ]; } || { [ "$2" = 1 ] && [ $rc -ne 0 ]; }; then echo "ok   $1"
  else echo "FAIL $1 (rc=$rc)"; fails=1; fi
  git reset -q --hard origin/main; git clean -fdq
}
commit() { git add -A && git commit -qm c; }

echo '{}' > .doc-sync/media/m.json; commit; expect "media file only passes" 0

printf 'import SupportVideo from "@/components/SupportVideo.astro";\n\n<SupportVideo slug="a" version="v1" kind="clip" title="t" width={1} height={1} />\n' >> src/content/docs/a.mdx
commit; expect "import + element passes" 0

echo 'Edited prose' >> src/content/docs/a.mdx; commit; expect "prose edit fails" 1

echo '<SupportVideo slug="a"' >> src/content/docs/a.mdx; commit; expect "multi-line element fails" 1

echo changed > other.txt; commit; expect "other file fails" 1

printf 'import SupportVideo from "x";\n' > src/content/docs/new.txt; commit; expect "non-mdx doc file fails" 1

sed -i.bak 's/Text/Texty/' src/content/docs/a.mdx; rm -f src/content/docs/a.mdx.bak; commit; expect "modified existing line fails" 1

# a removed body line that starts with "---" (frontmatter fence) is not a diff header
sed -i.bak '1d' src/content/docs/a.mdx; rm -f src/content/docs/a.mdx.bak; commit; expect "removed frontmatter fence fails" 1

exit $fails
