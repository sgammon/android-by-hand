#######################################
## Android by Hand: Project Settings ##
## --------------------------------- ##

ANDROID_SDK ?= $(ANDROID_HOME)
APILEVEL ?= 34
KOTLIN_VERSION ?= 2.1.20
KOTLIN_HASH ?= a118197b0de55ffab2bc8d5cd03a5e39033cfb53383d6931bc761dec0784891a
CLITOOLS_VERSION ?= 13114758_latest
USE_ELIDE ?= no
COSIGN ?= no
SIGNING ?= yes
PUSH ?= yes
PLATFORMS ?= linux/amd64,linux/arm64
CI_IMAGE_TAG ?= latest
CI_IMAGE ?= ghcr.io/sgammon/android-by-hand/ci
CI_IMAGE_ALPINE ?= ghcr.io/sgammon/android-by-hand/ci-alpine

# This build runs on JDK 24 normally. These flags will need tuning on earlier JDKs.
export JAVA_TOOL_OPTIONS ?= --enable-native-access=ALL-UNNAMED --illegal-native-access=allow

ELIDE ?= elide
ELIDE_VERSION ?= 1.0.0-beta2

ANDROID_JAR ?= $(ANDROID_SDK)/platforms/android-$(APILEVEL)/android.jar
CLASSPATH ?= $(ANDROID_JAR):libs/kotlin-android-extensions.jar
BUILDTOOLS_VERSION ?= $(APILEVEL).0.0

EXTRA_PATHS ?=
PATHS ?= $(ANDROID_SDK)/build-tools/$(BUILDTOOLS_VERSION):$(EXTRA_PATHS)
