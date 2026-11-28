#!/bin/sh
# Cut a release of the add-on from the current tip of main.
#
# The order matters:
#   1. Tag the commit and push the tag. CI builds the bridge image and the
#      add-on images for that tag (ghcr.io/bsaverino/govee2mqtt-{arch}:TAG).
#   2. Wait for that build to succeed.
#   3. Only then bump the version in addon/config.yaml, through a pull
#      request. Home Assistant offers the update as soon as it sees the new
#      version on main, so the images must already exist.
#
# Before running, add an entry for the release to addon/CHANGELOG.md and get
# it merged; Home Assistant shows that file on the update screen.
#
# Needs: git, gh (authenticated), a clean checkout of main in sync with origin.
set -e

REPO=bsaverino/govee2mqtt

if [ "$(git rev-parse --abbrev-ref HEAD)" != "main" ]; then
  echo "Run this from the main branch." >&2
  exit 1
fi
if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
  echo "The working tree has uncommitted changes." >&2
  exit 1
fi
git fetch --quiet origin main
if [ "$(git rev-parse HEAD)" != "$(git rev-parse origin/main)" ]; then
  echo "Local main is not in sync with origin/main." >&2
  exit 1
fi

TAG_NAME=${TAG_NAME:-$(git -c "core.abbrev=8" show -s "--format=%cd-%h" "--date=format:%Y.%m.%d")}
export TAG_NAME

if ! grep -q "\[$TAG_NAME\]" addon/CHANGELOG.md; then
  echo "Note: addon/CHANGELOG.md has no entry for $TAG_NAME."
fi

echo "Tagging $(git rev-parse --short HEAD) as $TAG_NAME"
git tag -m "Release $TAG_NAME" "$TAG_NAME"
git push origin "refs/tags/$TAG_NAME"

echo "Waiting for the release build..."
sleep 20
RUN_ID=$(gh run list --repo "$REPO" --branch "$TAG_NAME" --workflow "Container Build" --limit 1 --json databaseId --jq '.[0].databaseId')
if [ -z "$RUN_ID" ]; then
  echo "Could not find the release build for $TAG_NAME. Check GitHub Actions;" >&2
  echo "once it is green, bump addon/config.yaml with scripts/apply-tag.sh in a PR." >&2
  exit 1
fi
gh run watch "$RUN_ID" --repo "$REPO" --exit-status

BRANCH="release/$TAG_NAME"
git checkout -b "$BRANCH"
./scripts/apply-tag.sh
git add addon/config.yaml
git commit -m "chore(addon): bump version to $TAG_NAME"
git push -u origin "$BRANCH"
gh pr create --repo "$REPO" --base main --head "$BRANCH" \
  --title "chore(addon): bump version to $TAG_NAME" \
  --body "Release $TAG_NAME: the images are published, so the add-on version can move."
gh pr merge "$BRANCH" --repo "$REPO" --merge --delete-branch
git checkout main
git pull --ff-only origin main
echo "Released $TAG_NAME. Home Assistant will offer the update after its next store refresh."
