#!/usr/bin/env bash
# Classe une pull request : PATCH, RELEASE ou DOC.
# Usage : scripts/classify.sh <numéro de PR>     (GH_TOKEN et GITHUB_REPOSITORY requis)
#
# Règles, dans l'ordre :
#   1. label type:release / type:patch / type:doc  → ce type (release l'emporte)
#   2. branche release/*                           → RELEASE
#   3. uniquement docs/**, *.md ou LICENSE         → DOC
#   4. sinon                                       → PATCH
set -euo pipefail

PR="${1:?numéro de PR requis}"
data=$(gh pr view "$PR" --repo "$GITHUB_REPOSITORY" --json labels,headRefName,files)

labels=$(jq -r '.labels[].name' <<<"$data")
for t in release patch doc; do
  if grep -qx "type:$t" <<<"$labels"; then
    echo "${t^^}"; exit 0
  fi
done

head=$(jq -r '.headRefName' <<<"$data")
case "$head" in
  release/*|releases/*) echo RELEASE; exit 0 ;;
esac

files=$(jq -r '.files[].path' <<<"$data")
if [ -n "$files" ] && ! grep -qvE '^docs/|\.md$|^LICENSE$' <<<"$files"; then
  echo DOC; exit 0
fi

echo PATCH
