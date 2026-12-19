#!/bin/bash
# Packs a bootstrapped checkout of https://github.com/anthropics/rattle into
# one archive, and uploads it as a release of this repository, which the
# image is then built from.
#
#     ./pack.sh ~/rattle-src
#
# The checkout has to have its compiler at rattle/build/rattle, which
# rattle/bootstrap.sh makes in an hour or two. Uploading needs `gh`, logged in.
set -euo pipefail
source=$(cd "${1:?the path of a Rattle checkout}" && pwd)
test -x "$source/rattle/build/rattle" || { echo "no compiler at $source/rattle/build/rattle" >&2; exit 1; }
commit=$(git -C "$source" rev-parse HEAD)
test -z "$(git -C "$source" status --porcelain --untracked-files=no)" || { echo "the checkout has changes" >&2; exit 1; }
tag=rattle-${commit:0:12}
archive=${TMPDIR:-/tmp}/rattle-src.tar.zst

# Everything that is checked in, and of what the bootstrap built, only what
# Bazel reads: the compiler and three small folders.
tar --zstd -cf "$archive" -C "$source" \
    --exclude=.git --exclude='bazel-*' --exclude=target \
    --exclude=rattle/build/cargo --exclude='rattle/build/stage*' \
    .
echo "$commit" > "${TMPDIR:-/tmp}/RATTLE_COMMIT"
ls -lh "$archive"
sha256sum "$source/rattle/build/rattle"

gh release create "$tag" "$archive" "${TMPDIR:-/tmp}/RATTLE_COMMIT" --repo chalfel/rattlec \
    --title "Rattle at ${commit:0:12}" \
    --notes "A bootstrapped checkout of https://github.com/anthropics/rattle at commit $commit: its sources, and the compiler that its bootstrap.sh built from them. See LICENSE and NOTICE inside."
echo "$tag"
