#!/bin/bash
# Shows for every Git project in a folder what isn't committed or not on a server yet. It only reads,
# and never goes online.
#
#   overview.sh FOLDER [LEVELS]
#
# One line for each project, with tabs in between.
set -uo pipefail
root=${1:?"Which folder? overview.sh FOLDER [LEVELS]"}
levels=${2:-4}
[ -d "$root" ] || { echo "There is no folder $root" >&2; exit 1; }
printf 'PROJECT\tBRANCH\tCHANGED\tNEW\tNOT_PUSHED\tBEHIND\tSTASHES\tNOTE\n'
find "$root" -maxdepth "$((levels + 1))" \( -name node_modules -o -name Library -o -name .Trash -o -name .venv -o -name vendor \) -prune -o -name .git -print0 -prune 2>/dev/null |
  while IFS= read -r -d '' found; do
    project=$(dirname "$found")
    # No locks, and no helper program that a project's settings could name.
    g() { GIT_OPTIONAL_LOCKS=0 git -c core.fsmonitor=false -C "$project" "$@" 2>/dev/null; }
    shown=$(printf '%s' "$project" | tr '\t\n' '  ')
    if ! state=$(g status --porcelain=v2 --branch); then
      printf '%s\t?\t?\t?\t?\t?\t?\tGit could not read it\n' "$shown"
      continue
    fi
    branch=$(printf '%s\n' "$state" | sed -n 's/^# branch\.head //p')
    behind=$(printf '%s\n' "$state" | sed -n 's/^# branch\.ab .* -//p')
    changed=$(printf '%s\n' "$state" | grep -c '^[12u] ')
    new=$(printf '%s\n' "$state" | grep -c '^? ')
    head=$(g rev-parse --verify --quiet HEAD)
    waiting=$(g rev-list --count --branches ${head:+HEAD} --not --remotes)
    stashes=$(g stash list | wc -l | tr -d ' ')
    folder=$(cd "$project" && cd "$(g rev-parse --git-dir)" && pwd)
    note=()
    [ -z "$(g remote)" ] && note+=("on no server")
    [ -z "$head" ] && note+=("no commits yet")
    [ "$branch" = "(detached)" ] && note+=("on no branch")
    [ -e "$folder/MERGE_HEAD" ] && note+=("in the middle of a merge")
    { [ -d "$folder/rebase-merge" ] || [ -d "$folder/rebase-apply" ]; } && note+=("in the middle of a rebase")
    [ -f "$found" ] && note+=("worktree or submodule")
    text=$(IFS=,; printf '%s' "${note[*]-}")
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$shown" "$branch" "$changed" "$new" "${waiting:-0}" "${behind:-0}" "$stashes" "${text//,/, }"
  done
