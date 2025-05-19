#######################################
## Android by Hand: Project Settings ##
## --------------------------------- ##

ANDROID_SDK ?= $(ANDROID_HOME)
APILEVEL ?= 34
RELEASE ?= yes
USE_ELIDE ?= yes
COSIGN ?= no
SIGNING ?= yes
PUSH ?= yes
PLATFORMS ?= linux/amd64,linux/arm64
CI_IMAGE_TAG ?= latest
CI_IMAGE ?= ghcr.io/sgammon/android-by-hand/ci
CI_IMAGE_ALPINE ?= ghcr.io/sgammon/android-by-hand/ci-alpine

# This build runs on JDK 24 normally. These flags will need tuning on earlier JDKs.
export JAVA_TOOL_OPTIONS = --enable-native-access=ALL-UNNAMED --illegal-native-access=allow --sun-misc-unsafe-memory-access=allow -Xmx2g --finalization=disabled -XX:+UnlockExperimentalVMOptions -XX:-TieredCompilation -Xnoclassgc -Xshare:on -XX:SharedArchiveFile=$(JAVA_HOME)/lib/server/classes_coh.jsa -XX:+UseG1GC -XX:+UseCompactObjectHeaders
export JAVA_OPTS ?= $(JAVA_TOOL_OPTIONS)

ELIDE ?= elide
ELIDE_VERSION ?= 1.0.0-beta3-rc2

ANDROID_JAR ?= $(ANDROID_SDK)/platforms/android-$(APILEVEL)/android.jar
CLASSPATH ?= $(ANDROID_JAR):libs/kotlin-android-extensions.jar

BUILDTOOLS_VERSION ?= $(APILEVEL).0.0
BUILDTOOLS_HASH ?= 8137c2834dea05cb64c1a8bc041ea00fcd43e3a8a29429ad4f25b8ee51efebf6

KOTLIN_VERSION ?= 2.1.20
KOTLIN_HASH ?= a118197b0de55ffab2bc8d5cd03a5e39033cfb53383d6931bc761dec0784891a

CLITOOLS_VERSION ?= 13114758_latest
CLITOOLS_HASH ?= 7ec965280a073311c339e571cd5de778b9975026cfcbe79f2b1cdcb1e15317ee

EXTRA_PATHS ?= $(PATH)
PATHS ?= $(ANDROID_SDK)/build-tools/$(BUILDTOOLS_VERSION):$(EXTRA_PATHS)

ifeq ($(RELEASE),yes)
BUILDMODE ?= release
else
BUILDMODE ?= debug
endif
