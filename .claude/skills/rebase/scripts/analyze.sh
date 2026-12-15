#!/bin/bash
# Analyzes the relationship between HEAD and upstream/main
# Determines which rebase scenario applies (A, B, C, or D)
set -e

UPSTREAM_HEAD=$(git rev-parse upstream/main)
OUR_HEAD=$(git rev-parse HEAD)
MERGE_BASE=$(git merge-base HEAD upstream/main)

echo "=== Rebase Analysis ==="
echo "Our HEAD:      $(git log -1 --oneline HEAD)"
echo "Upstream HEAD: $(git log -1 --oneline upstream/main)"
echo "Merge base:    $(git log -1 --oneline "$MERGE_BASE")"
echo ""

if [ "$OUR_HEAD" = "$UPSTREAM_HEAD" ]; then
    echo "SCENARIO: A"
    echo "STATUS: HEAD and upstream/main are at the same commit. Nothing to do."

elif [ "$MERGE_BASE" = "$UPSTREAM_HEAD" ]; then
    OUR_COMMITS=$(git rev-list --count upstream/main..HEAD)
    echo "SCENARIO: B"
    echo "STATUS: Your $OUR_COMMITS commit(s) are already on top of upstream/main. Nothing to do."
    echo ""
    echo "Your commits on top:"
    git log --oneline upstream/main..HEAD

elif [ "$MERGE_BASE" = "$OUR_HEAD" ]; then
    UPSTREAM_COMMITS=$(git rev-list --count HEAD..upstream/main)
    echo "SCENARIO: C"
    echo "STATUS: Upstream has $UPSTREAM_COMMITS new commit(s). Fast-forward needed."
    echo ""
    echo "New upstream commits:"
    git log --oneline HEAD..upstream/main

else
    OUR_COMMITS=$(git rev-list --count "$MERGE_BASE"..HEAD)
    UPSTREAM_COMMITS=$(git rev-list --count "$MERGE_BASE"..upstream/main)
    echo "SCENARIO: D"
    echo "STATUS: Branches diverged. Upstream has $UPSTREAM_COMMITS new commit(s), you have $OUR_COMMITS commit(s) to rebase."
    echo ""
    echo "Your commits to rebase:"
    git log --oneline "$MERGE_BASE"..HEAD
    echo ""
    echo "New upstream commits:"
    git log --oneline "$MERGE_BASE"..upstream/main
fi
