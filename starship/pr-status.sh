#!/usr/bin/env bash
# Usage: pr-status.sh state   -> prints none|red|yellow|green
#        pr-status.sh label   -> prints "#<number>"
# Result is cached per repo+branch for TTL seconds so the prompt stays fast.
TTL=60
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/starship-pr"

command -v gh >/dev/null 2>&1 || exit 0
branch=$(git symbolic-ref --short -q HEAD 2>/dev/null) || exit 0
root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0

mkdir -p "$CACHE_DIR"
key=$(printf '%s:%s' "$root" "$branch" | cksum | tr -d ' ')
file="$CACHE_DIR/$key"

now=$(date +%s)
# BSD stat (macOS) first, then GNU stat (Linux)
mtime=$(stat -f %m "$file" 2>/dev/null || stat -c %Y "$file" 2>/dev/null || echo 0)

if (( now - mtime > TTL )); then
  result=$(gh pr view --json number,url,state,isDraft,reviewDecision,mergeable,statusCheckRollup --jq '
    if .state != "OPEN" then "none 0 -"
    else
      ([.statusCheckRollup[]? | (.conclusion // .state // "")] ) as $c
      | ([.statusCheckRollup[]? | (.status // "COMPLETED")] ) as $s
      | (if (.reviewDecision == "CHANGES_REQUESTED")
            or (.mergeable == "CONFLICTING")
            or ($c | any(. == "FAILURE" or . == "TIMED_OUT" or . == "CANCELLED" or . == "ERROR" or . == "STARTUP_FAILURE"))
         then "red"
         elif .isDraft
            or (.reviewDecision == "REVIEW_REQUIRED")
            or ($s | any(. != "COMPLETED"))
            or ($c | any(. == "PENDING" or . == "EXPECTED"))
         then "yellow"
         else "green" end) + " " + (.number | tostring) + " " + .url
    end' 2>/dev/null) || result="none 0 -"
  [ -z "$result" ] && result="none 0 -"
  printf '%s\n' "$result" > "$file"
fi

read -r state number url < "$file"
case "$1" in
  state) echo "$state" ;;
  label) [ "$state" != none ] && printf '\e]8;;%s\a#%s\e]8;;\a\n' "$url" "$number" ;;
esac
