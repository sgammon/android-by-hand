# android by hand

This repository defines a simple Android sample app, and everything needed to build it into a runnable APK; no traditional tooling (Gradle, Maven, etc.) is used.

Instead, the app is assembled "by hand" on the command line, using tools like `kotlinc` and `d8` directly from a Makefile.

## But why?

Android tooling can seem confusing and complex. Built this way, one can see every single step between source code and a running app, with no magic.

This sample currently uses **Android API level 34** with **Kotlin 2.1.10**.

## Usage

1) Clone the repo
2) `make`
3) On first make, you will be prompted to create a local keystore for signing.
4) On `make clean`, the built app is cleaned, and you can rebuild, but with crypto and other material ready.

The Makefile is self documenting. Run `make help` to see a list of possible tasks:

```
Android by Hand:
all                           Prepare deps and then build.
build                         Build all targets.
ci-image-alpine-inspect       Inspect the Alpine CI image.
ci-image-alpine               Build the CI image (Alpine).
ci-image-inspect              Inspect the Ubuntu CI image.
ci-image                      Build the CI image.
clean                         Clean built outputs (safe).
crypto                        Prepare signing material.
distclean                     Clean build outputs, dependencies, and crypto.
help                          Show this help text ('make help').
libs                          Install libraries from Maven in 'libs/'.
prep                          Prepare things like signing material.
rebuild                       Clean built outputs and re-build.
```

Certain flags affect the build, i.e. `make SOME_FLAG=[yes/no/or a value]`:

```
SIGNING=[yes/no]        # Whether to sign the APK during the build
COSIGN=[yes/no]         # Whether to invoke Cosign to attest container images to Sigstore
APILEVEL=[...]          # Android API level to build against; defaults to `34` at this time.
KOTLIN_VERSION=[...]    # Kotlin version to use; defaults to `2.1.21` at this time.
USE_ELIDE=[yes/no]      # Whether to use Elide during the build.
```

tl;dr:
```
git clone git@github.com:sgammon/android-by-hand.git && cd android-by-hand
make
```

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
- [ ] CI images are built in a cleanroom environment
- [ ] Strict workflow security: minimal permissions, sudo blocking, net auditing/blocking (StepSecurity)
- [ ] All downloads (dependencies, containers, and so on) are pinned and verified with at least an SHA1 digest
- [ ] Minimal secret sharing: signer material only accessible to release env
- [ ] [Sigstore][3] verification
- [ ] [SLSA Level III][4] support

[0]: https://github.com/sgammon/android-by-hand/pkgs/container/android-by-hand%2Fci
[1]: https://docs.github.com/en/actions/sharing-automations/reusing-workflows
[2]: https://chainguard.dev
[3]: https://sigstore.dev
[4]: https://slsa.dev
[5]: https://github.com/dependabot
[6]: https://docs.docker.com/build/metadata/attestations/sbom/
[7]: https://docs.docker.com/build/metadata/attestations/slsa-provenance/
