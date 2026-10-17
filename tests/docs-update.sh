#!/usr/bin/env bash
# 在 Linux 上运行；使用本地 Git 仓库，不访问生产服务器或 GitHub。
set -Eeuo pipefail

temporary="$(mktemp -d)"
trap 'rm -rf -- "$temporary"' EXIT
export GEEKAPI_DOCS_ROOT="$temporary/site"
export GIT_CONFIG_NOSYSTEM=1
export GIT_CONFIG_GLOBAL=/dev/null
export GIT_CONFIG_COUNT=1
export GIT_CONFIG_KEY_0="url.$temporary/remote.git.insteadOf"
export GIT_CONFIG_VALUE_0=git@github.com:qiu121/geekapi-docs.git
export GIT_AUTHOR_NAME=Test GIT_COMMITTER_NAME=Test
export GIT_AUTHOR_EMAIL=test@example.invalid GIT_COMMITTER_EMAIL=test@example.invalid
script="$(cd "$(dirname "$0")/.." && pwd)/scripts/update-docs.sh"

git init --quiet --bare "$temporary/remote.git"
git init --quiet -b gh-pages "$temporary/build"
cd "$temporary/build"
git remote add origin "$temporary/remote.git"
mkdir -p reference
printf 'first\n' > index.html
printf 'reference\n' > reference/index.html
printf 'obsolete\n' > old.js
git add .
git commit --quiet -m first
git push --quiet origin gh-pages

mkdir -p "$GEEKAPI_DOCS_ROOT/downloads"
printf 'installer\n' > "$GEEKAPI_DOCS_ROOT/downloads/keep.msi"
bash "$script"
cmp index.html "$GEEKAPI_DOCS_ROOT/live/index.html"
test -s "$GEEKAPI_DOCS_ROOT/last-successful-update"
live_inode="$(stat -c %i "$GEEKAPI_DOCS_ROOT/live")"

printf 'second\n' > index.html
rm old.js
git add -A
git commit --quiet -m second
# Actions 每次重建 gh-pages 的历史，更新脚本必须接受强制更新。
git checkout --quiet --orphan rebuilt
git commit --quiet -m rebuilt
git push --quiet --force origin HEAD:gh-pages
bash "$script"
cmp index.html "$GEEKAPI_DOCS_ROOT/live/index.html"
test ! -e "$GEEKAPI_DOCS_ROOT/live/old.js"
test "$live_inode" = "$(stat -c %i "$GEEKAPI_DOCS_ROOT/live")"
test "$(cat "$GEEKAPI_DOCS_ROOT/downloads/keep.msi")" = installer
printf 'known-success\n' > "$GEEKAPI_DOCS_ROOT/last-successful-update"
cp "$GEEKAPI_DOCS_ROOT/last-successful-update" "$temporary/success"

rm reference/index.html
git add -A
git commit --quiet -m incomplete
git push --quiet --force origin HEAD:gh-pages
if bash "$script"; then
  printf 'Expected incomplete build to fail\n' >&2
  exit 1
fi
test "$(cat "$GEEKAPI_DOCS_ROOT/live/index.html")" = second
test -s "$GEEKAPI_DOCS_ROOT/live/reference/index.html"
cmp "$temporary/success" "$GEEKAPI_DOCS_ROOT/last-successful-update"

mv "$temporary/remote.git" "$temporary/unavailable.git"
flock "$GEEKAPI_DOCS_ROOT/.update.lock" bash "$script"
if bash "$script"; then
  printf 'Expected unavailable remote to fail\n' >&2
  exit 1
fi
test "$(cat "$GEEKAPI_DOCS_ROOT/live/index.html")" = second
cmp "$temporary/success" "$GEEKAPI_DOCS_ROOT/last-successful-update"
test -z "$(find "$GEEKAPI_DOCS_ROOT" -maxdepth 1 -name '.stage.*' -print -quit)"
printf 'Documentation sync checks passed.\n'
