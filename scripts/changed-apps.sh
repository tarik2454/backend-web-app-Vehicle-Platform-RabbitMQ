#!/bin/sh
set -eu

# Keep these paths in sync with each application's CI workflow.
for app in user-service vehicle-service; do
  # Treat moves between apps as a deletion and an addition.
  if git diff --quiet --no-renames "$@" -- "$app/" .husky/ \
    scripts/changed-apps.sh ".github/workflows/$app-ci.yml" \
    .github/workflows/deploy.yml; then
    continue
  else
    status=$?
    [ "$status" -eq 1 ] || exit "$status"
  fi
  echo "$app"
done
