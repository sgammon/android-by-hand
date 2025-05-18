# android by hand

This repository defines a simple Android sample app, and everything needed to build it into a runnable APK; no traditional tooling (Gradle, Maven, etc.) is used.

Instead, the app is assembled "by hand" on the command line, using tools like `kotlinc` and `d8` directly from a Makefile.

## But why?

Android tooling can seem confusing and complex. Built this way, one can see every single step between source code and a running app, with no magic.

## Usage

1) Clone the repo
2) `make`
3) On first make, you will be prompted to create a local keystore for signing.
4) On `make clean`, the built app is cleaned, and you can rebuild, but with crypto and other material ready.

The Makefile is self documenting. Run `make help` to see a list of possible tasks:

```console
Android by Hand:
[36mall                           [0m Prepare deps and then build.
[36mbuild                         [0m Build all targets.
[36mci-image                      [0m Build the CI image.
[36mclean                         [0m Clean built outputs (safe).
[36mcrypto                        [0m Prepare signing material.
[36mdistclean                     [0m Clean build outputs, dependencies, and crypto.
[36mhelp                          [0m Show this help text ('make help').
[36mlibs                          [0m Install libraries from Maven in 'libs/'.
[36mprep                          [0m Prepare things like signing material.
[36mrebuild                       [0m Clean built outputs and re-build.
```

