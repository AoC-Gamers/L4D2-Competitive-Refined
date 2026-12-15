#!/usr/bin/env bash
# Probe both runtimes before the single Linux upload. Never rebuild the package here.
set -euo pipefail

zip="$PWD/dist/l4d2cr-linux-dev.zip"
checksum=$(sha256sum "$zip")
digest=${checksum%% *}
mkdir -p .build
probe=$(mktemp -d "$PWD/.build/compat.XXXXXXXX")
trap 'rm -rf -- "$probe"' EXIT
gcc -m32 -Wall -Wextra -Werror scripts/ci/load-library.c -o "$probe/load-library" -ldl
cp deps/native/hl2sdk/lib/linux/{libtier0_srv,libvstdlib_srv}.so "$probe/"
chmod 755 "$probe"

failed=0
for release in 24.04 26.04; do
    echo "Testing Ubuntu $release with SHA-256 $digest"
    if docker run --rm -i --platform linux/amd64 \
        --mount "type=bind,src=$zip,dst=/package.zip,readonly" \
        --mount "type=bind,src=$probe,dst=/probe,readonly" \
        --workdir /test "ubuntu:$release" bash -seu -- "$release" "$digest" <<'CONTAINER'
. /etc/os-release
[[ "$ID" == ubuntu && "$VERSION_ID" == "$1" ]]
echo "$2  /package.zip" | sha256sum --check

dpkg --add-architecture i386
apt-get -qq -o Acquire::Retries=3 update
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    libc6:i386 libgcc-s1:i386 libstdc++6:i386 zlib1g:i386 unzip >/dev/null
dpkg-query -W libc6:i386 libstdc++6:i386

# Only the two engine libraries are supplied by the SDK. Use Ubuntu for everything else.
unzip -q /package.zip 'base/*.so' 'competitive/*.so'
shopt -s globstar nullglob
base=(base/**/*.so)
competitive=(competitive/**/*.so)
(( ${#base[@]} > 0 && ${#competitive[@]} > 0 ))
for lib in "${base[@]}" "${competitive[@]}"; do
    setpriv --reuid=nobody --regid=nogroup --clear-groups --no-new-privs \
        env LD_LIBRARY_PATH=/probe /probe/load-library "$lib" || {
            echo "Ubuntu $1 failed to load $lib" >&2
            exit 1
        }
done
echo "Ubuntu $1 loaded ${#base[@]} base and ${#competitive[@]} competitive libraries."
CONTAINER
    then
        status=passed
    else
        status=failed
        failed=1
    fi
    if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
        echo "- Ubuntu $release x86 library loading **$status** (SHA-256 \`$digest\`)" >> "$GITHUB_STEP_SUMMARY"
    fi
done
echo "$digest  $zip" | sha256sum --check
exit "$failed"
