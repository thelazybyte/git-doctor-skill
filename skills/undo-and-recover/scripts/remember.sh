#!/bin/bash
# Saves how a Git project is right now, so that every undo can be undone.
#
#   remember.sh [FOLDER]
#
# Commits, changes and new files go into a commit of their own, under refs/rescue/. Files, branches and
# the staged state stay as they are, and nothing is sent anywhere. Files that Git ignores aren't saved.
set -euo pipefail
cd "${1:-.}"
top=$(git rev-parse --show-toplevel)
cd "$top"
index=$(mktemp "${TMPDIR:-/tmp}/remember.XXXXXX")
trap 'rm -f "$index" "$index.lock"' EXIT
rm -f "$index"
export GIT_INDEX_FILE="$index"
parent=()
if head=$(git rev-parse --verify --quiet HEAD); then
  git read-tree "$head"
  parent=(-p "$head")
fi
git add --all
tree=$(git write-tree)
who=(-c user.name=rescue -c user.email=rescue@localhost -c commit.gpgsign=false)
saved=$(git "${who[@]}" commit-tree "$tree" ${parent[@]+"${parent[@]}"} -m "How it was on $(date '+%Y-%m-%d %H:%M:%S')")
name="refs/rescue/$(date +%Y%m%d-%H%M%S)-$$"
git update-ref "$name" "$saved"
echo "Saved as $name"
