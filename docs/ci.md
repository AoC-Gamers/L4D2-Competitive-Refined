# Continuous integration

[Documentation](../README.md#documentation) · [Development](development.md) · [Packaging](packaging.md)

The [build workflow](../.github/workflows/build.yml) runs on pushes and pull requests targeting `develop` or `main`, and on manual dispatch. Only branch pushes can publish releases. Pull requests and manual runs build and validate artifacts with read-only permissions. No job deploys to a server.

The independent [upstream monitor](upstream.md) checks SirPlease for changes every six hours and maintains a GitHub review issue. Its scheduled checks run separately from the build and release jobs.

## Variables

The [configuration step](../scripts/ci/configure.py) resolves the build settings once before either platform starts. Make receives the same eleven public values on both platforms. No local `.env`, secret file or personal compiler path is transferred.

The AoC-Gamers organization supplies these required Actions variables. Enable access for this repository.

| Variable | Purpose |
| --- | --- |
| `L4D2_EXT_WINDOWS_RUNNER` | Windows runner label with Visual Studio x86 tools. |
| `SOURCEMOD_VERSION` | Required major and minor series, for example `1.12`. |

Use **Settings → Secrets and variables → Actions → Variables** for repository overrides. Unset values use the checked-in [.env.example](../.env.example) defaults.

| Repository variables | Purpose |
| --- | --- |
| `SM_VERSION` | Four-part release matching the organization series. |
| `SM_SHA256_LINUX`, `SM_SHA256_WINDOWS` | Both release archive checksums. Change them together with the release. |
| `MMS_VERSION`, `MMS_SHA256_LINUX`, `MMS_SHA256_WINDOWS` | Four-part Metamod:Source runtime release and both archive checksums. |
| `HL2SDK_COMMIT`, `METAMOD_SOURCE_COMMIT`, `SOURCEMOD_COMMIT`, `AMTL_COMMIT`, `SOURCEPAWN_COMMIT` | Full Git revisions of the native SDK dependencies. |

To initialize repository variables explicitly, review the eleven public values in the example first. The following optional command creates or replaces the corresponding repository overrides. These overrides continue to take precedence when the example file changes.

```sh
gh variable set --repo AoC-Gamers/L4D2-Competitive-Refined --env-file .env.example
```

Keep credentials and machine-specific values out of the example. When changing SDK revisions, update the checked-in defaults as well so contributors can reproduce the CI build.

## Platform jobs

The configuration job runs [override](overrides.md) and package tests plus `make validate-cfg` before downloading SDKs. It checks the [manual CFGs](../cfg/README.md) against the package map and runs the validator tests. The preflight models the eight stock SourceMod plugin paths loaded by the profiles. Each platform repeats the checks using the actual files from both installation trees during packaging and ZIP verification.

One configuration job prepares a two-entry matrix. Linux and Windows run independently with fail-fast disabled. The Linux build uses the fixed `ubuntu-24.04` runner to target the [minimum server version](installation.md#server-requirements). The previous `L4D2_EXT_LINUX_RUNNER` variable has no effect. Each platform keeps the same runner and workspace from checkout through upload.

1. Check out the triggering revision and prepare Python, GNU Make and the x86 toolchain. Linux uses GCC multilib. Windows locates Visual Studio 2022 with `vswhere` and runs `Launch-VsDevShell.ps1` with an x64 host and x86 target. The workflow passes the compiler paths, include directories and libraries to later Make steps.
2. Restore the seven independent caches described below. Run `make deps` once to verify cached inputs and fetch missing dependencies.
3. Run `make build`. Both setup and compilation use up to four parallel Make jobs, limited by the CPUs available to the runner.
4. Run `make -o build package` to package the binaries just compiled in this workspace. The GNU Make `-o build` flag skips the build prerequisite for this step only. For local use, run `make package` to rebuild normally.
5. Run `make validate-artifact` on each platform. On Linux, run `make test-linux-compat` before uploading the verified ZIP. Both Ubuntu checks must pass for the Linux upload to run.

## Linux compatibility

The [compatibility test](../scripts/ci/test-linux-compat.sh) mounts the same `dist/l4d2cr-linux-dev.zip` read-only in two disposable containers, `ubuntu:24.04` and `ubuntu:26.04`. Both verify the ZIP's SHA-256 and install their own i386 runtime libraries. The job summary records both outcomes and the digest. A failure on either release blocks the single Linux upload.

Each container extracts the shared libraries from `base/` and `competitive/`. A [32-bit probe](../scripts/ci/load-library.c) loads each library in a separate unprivileged process with `dlopen(RTLD_NOW)` to resolve symbols immediately. Only `libtier0_srv.so` and `libvstdlib_srv.so` come from the pinned L4D2 SDK. They stay outside the ZIP.

This checks native loading and dependency resolution. The probe exits before shutdown callbacks because the game and SourceMod have not initialized the modules. Server startup, plugin initialization, unloading and gameplay require separate tests.

To reproduce the checks on an x86-64 Linux host with Docker, the [build prerequisites](development.md#first-build) and network access to Ubuntu repositories, run the following from the repository root.

```sh
make deps
make package
make validate-artifact
make test-linux-compat
```

The last command compiles only the probe. It reuses the existing ZIP and the SDK prepared by `make deps`.

## Cache keys

Each key includes the runner label and platform. Separate SourceMod and Metamod:Source runtime caches store the original releases keyed by version and platform checksum. Make verifies both archives during setup and again before packaging. The SourceMod archive also provides the compiler. Only the filtered L4D2 x86 runtime enters `base/`. The configuration job tests the filter, and each platform verifies the selected native headers. HL2SDK, Metamod:Source, SourceMod, AMTL and SourcePawn each have their own SDK cache keyed by name and full commit. Make checks the local revisions and working trees even on a cache hit.

Changing one SDK revision invalidates only its cache on each platform. Changes to unrelated settings and documentation leave the keys intact. If the stored format changes, bump the affected key prefix in the workflow.

## Release channels

| Push to | GitHub Release | Linux | Windows |
| --- | --- | --- | --- |
| `main` (default) | [channel/latest](https://github.com/AoC-Gamers/L4D2-Competitive-Refined/releases/latest) | `l4d2cr-linux-latest.zip` | `l4d2cr-win-latest.zip` |
| `develop` | [channel/develop](https://github.com/AoC-Gamers/L4D2-Competitive-Refined/releases/tag/channel/develop) (prerelease) | `l4d2cr-linux-dev.zip` | `l4d2cr-win-dev.zip` |

Only the `publish` job has `contents: write`. It waits for both platforms, including both Ubuntu checks. The [publisher](../scripts/ci/publish.sh) downloads the two original ZIPs by artifact ID from the current run, checks their SHA-256 digests against Actions and verifies the commit, OS and x86 architecture in each manifest. The main channel changes the filenames only. Both channels include `SHA256SUMS`. To check both downloads in the same directory, run `sha256sum --check SHA256SUMS`.

Each channel reuses its release and moves its tag to the published commit. The publisher skips commits that are no longer at the branch tip. The release notes link the exact source archive and workflow run. Save the commit and checksums when you need to identify an older installation. Rerun a failed push workflow on the current tip to retry publication.

## Downloads

Open **Actions → Build and release → run → Artifacts** and select `l4d2cr-linux-dev.zip` or `l4d2cr-win-dev.zip`. The job summary links the project source ZIP at the checked-out revision and the matching framework tags. Follow the [installation guide](installation.md) to choose which directories to copy. The package log prints the SHA-256. A passing build verifies the package against its inputs. Server loading and gameplay require separate tests.
