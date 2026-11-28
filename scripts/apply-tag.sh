#!/bin/sh
# Sets the add-on version in addon/config.yaml.
# Usage: TAG_NAME=2026.11.27-3ebb1902 ./scripts/apply-tag.sh
# With no TAG_NAME, the version is derived from the current commit.
set -e
TAG_NAME=${TAG_NAME:-$(git -c "core.abbrev=8" show -s "--format=%cd-%h" "--date=format:%Y.%m.%d")}
# Written this way so it works with both GNU sed (Linux) and BSD sed (macOS)
sed "s/^version:.*/version: \"$TAG_NAME\"/" addon/config.yaml > addon/config.yaml.tmp
mv addon/config.yaml.tmp addon/config.yaml
echo "addon/config.yaml version set to $TAG_NAME"
