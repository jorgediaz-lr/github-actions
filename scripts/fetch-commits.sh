#!/bin/bash

# Fetches only what changes.sh needs to check the commits in <base>..<head>:
# those commits, the files they change and .github/CODEOWNERS. A full checkout
# of liferay-portal takes about one minute.

set -o errexit
set -o nounset
set -o pipefail

if [ $# -ne 4 ]; then
    echo "Usage: $0 <repository-url> <base-sha> <head-sha> <directory>" >&2
    exit 1
fi

REPOSITORY_URL="$1"
BASE="$2"
HEAD_SHA="$3"
DIRECTORY="$4"

git init --quiet "$DIRECTORY"
cd "$DIRECTORY"

git remote add origin "$REPOSITORY_URL"

# Download commits and folders, but leave out file contents (blobs)

git config remote.origin.promisor true
git config remote.origin.partialclonefilter blob:none

git sparse-checkout set --no-cone /.github/CODEOWNERS

git fetch --quiet --no-tags --depth=1 origin "$BASE"
git fetch --quiet --no-tags origin "$HEAD_SHA"

git checkout --quiet --detach "$HEAD_SHA"

# Download the contents of all the changed files at once. Otherwise, git
# downloads them commit by commit when it shows the diffs, which is much slower.

BLOBS=$(git log --format= --no-abbrev --no-renames --raw "$BASE..HEAD" | awk '{for (i = 3; i <= 4; i++) if ($i !~ /^0+$/) print $i}' | sort -u)

if [ -n "$BLOBS" ]; then
    git -c fetch.negotiationAlgorithm=noop fetch --filter=blob:none --no-tags --no-write-fetch-head --quiet --stdin origin <<< "$BLOBS"
fi
