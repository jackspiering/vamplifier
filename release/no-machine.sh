#!/bin/sh
# Did a try of a workflow fail only because GitHub had no machine for a job? Prints
# "yes" or "no". In practice that machine is a Mac.
#
# GitHub gives up after about 15 minutes, and calls the job cancelled. Only a message
# on the job says why.
#
# usage: no-machine.sh RUN ATTEMPT    (with GH_TOKEN and GH_REPO)
set -eu
# These two fail along with any other job, so they say nothing about the reason.
jobs=$(gh api --paginate "repos/$GH_REPO/actions/runs/$1/attempts/$2/jobs?per_page=100" --jq '
  .jobs[]
  | select(.conclusion != "success" and .conclusion != "skipped")
  | select(.name | endswith("All checks") or endswith("All checks and macOS") | not)
  | "\(.id) \(.name)"')
answer=no
while read -r id name; do
  if [ -z "$id" ]; then continue; fi
  why=$(gh api "repos/$GH_REPO/check-runs/$id/annotations" --jq '.[].message')
  case $why in
    *"not acquired by Runner"*) echo "$name: no machine" >&2; answer=yes ;;
    *) echo "$name: something else" >&2; answer=no; break ;;
  esac
done <<EOT
$jobs
EOT
echo "$answer"
