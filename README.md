# android by hand

[![CI - Push](https://github.com/sgammon/android-by-hand/actions/workflows/on.push.yml/badge.svg)](https://github.com/sgammon/android-by-hand/actions/workflows/on.push.yml)

This repository defines a simple Android sample app, and everything needed to build it into a runnable APK; no traditional tooling (Gradle, Maven, etc.) is used.

Instead, the app is assembled "by hand" on the command line, using tools like `kotlinc` and `d8` directly from a Makefile.

## But why?

Android tooling can seem confusing and complex. Built this way, one can see every single step between source code and a running app, with no magic.

This sample currently uses **Android API level 34** with **Kotlin 2.1.10**.

## Usage

tl;dr:
```
git clone git@github.com:sgammon/android-by-hand.git && cd android-by-hand
make
```

### Getting Started

1) Clone the repo
2) `make`
3) On first make, you will be prompted to create a local keystore for signing.
4) On `make clean`, the built app is cleaned, and you can rebuild, but with crypto and other material ready.

The Makefile is self documenting. Run `make help` to see a list of possible tasks:

```
Android by Hand:
all                           Prepare deps and then build.
build                         Build all targets.
check                         Checks the build environment.
ci-image-alpine-inspect       Inspect the Alpine CI image.
ci-image-alpine               Build the CI image (Alpine).
ci-image-inspect              Inspect the Ubuntu CI image.
ci-image                      Build the CI image.
ci-images                     Build all CI images.
clean                         Clean built outputs (safe).
crypto                        Prepare signing material.
distclean                     Clean build outputs, dependencies, and crypto.
help                          Show this help text ('make help').
libs                          Install libraries from Maven in 'libs/'.
prep                          Prepare things like signing material.
rebuild                       Clean built outputs and re-build.
update-env                    Update build settings.
```

Certain flags affect the build, i.e. `make SOME_FLAG=[yes/no/or a value]`:

```
SIGNING=[yes/no]        # Whether to sign the APK during the build
COSIGN=[yes/no]         # Whether to invoke Cosign to attest container images to Sigstore
APILEVEL=[...]          # Android API level to build against; defaults to `34` at this time.
KOTLIN_VERSION=[...]    # Kotlin version to use; defaults to `2.1.20` at this time.
USE_ELIDE=[yes/no]      # Whether to use Elide during the build.
PLATFORMS=[...]         # Container platforms to build; defaults to `linux/amd64,linux/arm64`.
PUSH=[yes/no]           # Whether to push container images after building.
CI_IMAGE_TAG=[...]      # Tag name for leaf container images; defaults to `latest`.
CI_IMAGE=[...]          # Change the Ubuntu builder image; defaults to `ghcr.io/sgammon/android-by-hand/ci`.
CI_IMAGE_ALPINE=[...]   # Change the Alpine builder image; defaults to `ghcr.io/sgammon/android-by-hand/ci-alpine`.
```

These values can be edited in `Settings.mk`. If you edit this file, run `make update-env` to update the build environment, which factors into `make [ci-images|ci-image|ci-image-alpine]`.

### Usage with Elide

[Elide][8] is a polyglot runtime which can run Kotlin directly; it also includes the Kotlin Compiler, built as a native binary.

Pass `USE_ELIDE=yes` to use Elide in place of the stock Kotlin Compiler, which can accelerate the build even further. The output created by Elide is identical to stock `kotlinc` for a given version of Kotlin.

> [!NOTE]
> Elide supports `kotlinc` for this use case at `1.0.0-beta3-rc3` or greater.

## Sample CI

The CI setup for this repo uses stock GitHub Actions runners. How is it able to build an Android app in less than a minute?

1) The CI runner downloads a pre-built [container image][0] with a sealed Android build environment.
2) Within that container, the app is cloned and built.
3) The APK is published as a workflow artifact.

All of this happens within a [Reusable Workflow][1] which can be dispatched consistently from `main` `push` events and PR events. Subsequent workflow steps, like testing, can use the artifact parameters to download the resulting APK and do stuff with it.

### Container Images

Two CI container images exist: one which is based on Ubuntu/GNU libc, and one which uses Alpine/Chainguard/Musl libc. The Alpine image ends up smaller, and can produce full SBOM and provenance material.

Only necessary packages for the build are installed in these images to keep them as trim and secure as possible. Image sizes are roughly:

| Container Image | Size | Base | Description |
| --------------- | ---- | ---- | ----------- |
| `ghcr.io/sgammon/android-by-hand/ci` | 1.8GB | `ubuntu` | Ubuntu builder image. |
| `ghcr.io/sgammon/android-by-hand/ci-alpine` | 340MB | `alpine` | Alpine base image, assembled by [`apko`][9]. |
| `ghcr.io/sgammon/android-by-hand/ci-alpine-runner` | 1.3GB | `.../ci-alpine` | Alpine runner image with Android tools. |

Runner images are available for `amd64` and `arm64`. The Ubuntu image publishes a multi-arch manifest; the Alpine image uses tags (i.e. `latest-amd64` and `latest-arm64`).

> [!TIP]
> Run `make [ci-image-inspect|ci-image-alpine-inspect]` to run [Dive][8] on either image.

### Build Avoidance/Performance

Despite the quick build speed, this repo doesn't make use of fancy runners or GHA caching. The app is built from scratch each time (it's just one file, but, you know). It never changes, so caching would be cheating in this demonstration.

Other avoidance:

- [ ] The Android app is only built if needed
- [ ] When it changes, the Android app is tested

### Supply Chain Security

This repo attempts to be minimal, secure, and manual all at once (an interesting mix!).

- [x] Android app built in cleanroom environment
- [x] Automatic dependency updates ([Dependabot][5])
- [x] Container images use [SBOMs][6] and [provenance attestations][7]
- [x] Minimal surface: no public images, few CI dependencies, strong base images ([Chainguard][2])
- [x] [Sigstore][3] attestation
- [x] All downloads (dependencies, containers, and so on) are pinned and verified with at least an SHA1 digest
- [x] Single + aligned definition of all key dependencies
- [x] CI images are built in a cleanroom environment
- [x] [SLSA Level III][4] support for CI env
- [ ] Strict workflow security: minimal permissions, sudo blocking, net auditing/blocking (StepSecurity)
- [ ] Minimal secret sharing: signer material only accessible to release env
- [ ] [Sigstore][3] verification
- [ ] [SLSA Level III][4] end-to-end

[0]: https://github.com/sgammon/android-by-hand/pkgs/container/android-by-hand%2Fci
[1]: https://docs.github.com/en/actions/sharing-automations/reusing-workflows
[2]: https://chainguard.dev
[3]: https://sigstore.dev
[4]: https://slsa.dev
[5]: https://github.com/dependabot
[6]: https://docs.docker.com/build/metadata/attestations/sbom/
[7]: https://docs.docker.com/build/metadata/attestations/slsa-provenance/
[8]: https://github.com/wagoodman/dive
[9]: https://github.com/chainguard-dev/apko
