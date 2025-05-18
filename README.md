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

```
Android by Hand:
all                           Prepare deps and then build.
build                         Build all targets.
ci-image                      Build the CI image.
clean                         Clean built outputs (safe).
crypto                        Prepare signing material.
distclean                     Clean build outputs, dependencies, and crypto.
help                          Show this help text ('make help').
libs                          Install libraries from Maven in 'libs/'.
prep                          Prepare things like signing material.
rebuild                       Clean built outputs and re-build.
```

tl;dr:
```
git clone git@github.com:sgammon/android-by-hand.git && cd android-by-hand
make
```

