#!/usr/bin/env bash
# Publish the two already-validated ZIPs from this workflow run.
set -euo pipefail

case "$GITHUB_REF" in
    refs/heads/main)    tag=channel/latest;  suffix=latest; prerelease=false; latest=true ;;
    refs/heads/develop) tag=channel/develop; suffix=dev;    prerelease=true;  latest=false ;;
    *) echo "Unexpected release ref: $GITHUB_REF" >&2; exit 1 ;;
esac

repo="repos/$GITHUB_REPOSITORY"
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
cd "$stage"
export GH_REPO="$GITHUB_REPOSITORY"
artifacts=$(gh api "$repo/actions/runs/$GITHUB_RUN_ID/artifacts")
for platform in linux win; do
    name="l4d2cr-$platform-$suffix.zip"
    entry=$(jq -e --arg file "l4d2cr-$platform-dev.zip" '
        [.artifacts[] | select(.name == $file and .expired == false)]
        | if length == 1 then .[0] else error("Expected one artifact for " + $file) end
    ' <<< "$artifacts")
    id=$(jq -er '.id' <<< "$entry")
    digest=$(jq -er '.digest | capture("^sha256:(?<hash>[a-f0-9]{64})$").hash' <<< "$entry")
    gh api "$repo/actions/artifacts/$id/zip" > "$name"
    echo "$digest  $name" >> SHA256SUMS
done
sha256sum --check SHA256SUMS

for platform in linux win; do
    unzip -p "l4d2cr-$platform-$suffix.zip" manifest.json |
        jq -e --arg rev "$GITHUB_SHA" --arg os "${platform/win/windows}" \
            '.source.commit == $rev and .platform == $os and .architecture == "x86"' >/dev/null
done

# A rerun of an old commit must never roll a channel back.
head_sha=$(gh api "$repo/git/ref/${GITHUB_REF#refs/}" --jq '.object.sha')
if [[ "$head_sha" != "$GITHUB_SHA" ]]; then
    echo "Skipping publication because the branch has advanced."
    exit 0
fi
title="L4D2 Competitive Refined ($suffix)"
url="$GITHUB_SERVER_URL/$GITHUB_REPOSITORY"
cat > notes.md <<EOF
Built from [$GITHUB_SHA]($url/commit/$GITHUB_SHA) for Linux and Windows x86.

Choose the ZIP for your server OS and verify it with \`SHA256SUMS\`.
Read the [installation guide]($url/blob/$GITHUB_SHA/docs/installation.md) and [component notices]($url/blob/$GITHUB_SHA/docs/packaging.md#redistribution-review).

[Source code]($url/archive/$GITHUB_SHA.zip) · [Build and checks]($url/actions/runs/$GITHUB_RUN_ID)
EOF
flags=(--title "$title" --notes-file notes.md --target "$GITHUB_SHA" --prerelease="$prerelease" --latest="$latest")
assets=("l4d2cr-linux-$suffix.zip" "l4d2cr-win-$suffix.zip" SHA256SUMS)
if gh release view "$tag" >/dev/null 2>&1; then
    gh release upload "$tag" "${assets[@]}" --clobber
    gh api --method PATCH "$repo/git/refs/tags/$tag" -f sha="$GITHUB_SHA" -F force=true --silent
    gh release edit "$tag" "${flags[@]}"
else
    gh release create "$tag" "${flags[@]}" "${assets[@]}"
fi
