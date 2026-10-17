#!/usr/bin/env bash
set -Eeuo pipefail
umask 022

root="${GEEKAPI_DOCS_ROOT:-/opt/geekapi-docs}"
mirror="$root/repository.git"
live="$root/live"
repository=git@github.com:qiu121/geekapi-docs.git

mkdir -p "$root"
exec 9>"$root/.update.lock"
flock -n 9 || exit 0

export GIT_TERMINAL_PROMPT=0
export GIT_SSH_COMMAND="ssh -i \"$root/.ssh/github_ed25519\" -o IdentitiesOnly=yes -o UserKnownHostsFile=\"$root/.ssh/known_hosts\" -o StrictHostKeyChecking=yes -o BatchMode=yes -o ConnectTimeout=15"

if [[ ! -d "$mirror/objects" ]]; then
  git init --bare "$mirror"
  git --git-dir="$mirror" remote add origin "$repository"
fi
git --git-dir="$mirror" fetch --quiet --depth=1 origin refs/heads/gh-pages

stage="$(mktemp -d "$root/.stage.XXXXXX")"
trap 'rm -rf -- "$stage"' EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM
git --git-dir="$mirror" archive FETCH_HEAD | tar -x -C "$stage"
if [[ ! -s "$stage/index.html" || ! -s "$stage/reference/index.html" ]]; then
  printf 'Incomplete documentation build; keeping the current site.\n' >&2
  exit 1
fi

# 保留 live 目录本身，避免 Caddy 的 bind mount 继续指向旧目录。
chmod 0755 "$stage"
mkdir -p "$live"
rsync --archive --delay-updates --delete-delay "$stage/" "$live/"
date -u +%Y-%m-%dT%H:%M:%SZ > "$root/last-successful-update"
