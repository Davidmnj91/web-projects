#!/bin/bash

# Vercel "Ignored Build Step" for the apps in this monorepo.
# Runs from the project Root Directory (e.g. apps/lea4int) before install.
# Exit 1 -> Vercel builds. Exit 0 -> Vercel cancels the deployment.

PACKAGE=$(node -p "require('./package.json').name")

echo "🌿 Branch: $VERCEL_GIT_COMMIT_REF"
echo "📦 Package: $PACKAGE"

# Compare against the last successful deployment of this branch when Vercel provides it.
# Otherwise (first deployment of a branch) compare the whole branch against main,
# not just the last commit.
BASE="$VERCEL_GIT_PREVIOUS_SHA"

if [ -n "$BASE" ] && ! git cat-file -e "$BASE^{commit}" 2>/dev/null; then
  echo "⚠️  Previous deployment $BASE is not in the clone. Comparing against main instead."
  BASE=""
fi

if [ -z "$BASE" ]; then
  if git fetch --quiet --depth=100 origin main 2>/dev/null; then
    BASE=$(git merge-base HEAD FETCH_HEAD 2>/dev/null)
  fi
fi

if [ -z "$BASE" ]; then
  echo "⚠️  Could not determine a base commit. Building to be safe."
  exit 1
fi

echo "🔍 Checking changes since $BASE..."

# --exit-code: 1 if the package is affected (build), 0 if not (cancel).
# Any error also exits non-zero, so Vercel builds rather than silently skipping.
npx --yes turbo@^2 query affected --packages "$PACKAGE" --base "$BASE" --exit-code > /dev/null
EXIT_CODE=$?

if [ $EXIT_CODE -eq 0 ]; then
  echo "🛑 $PACKAGE is not affected. Cancelling deployment."
else
  echo "✅ $PACKAGE is affected. Proceeding with deployment."
fi

exit $EXIT_CODE
