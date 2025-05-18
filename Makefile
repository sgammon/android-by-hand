ANDROID_SDK ?= $(ANDROID_HOME)
APILEVEL ?= 34
KOTLIN_VERSION ?= 2.1.21
USE_ELIDE ?= yes
COSIGN ?= no
SIGNING ?= yes

ELIDE ?= elide
ANDROID_JAR ?= $(ANDROID_SDK)/platforms/android-$(APILEVEL)/android.jar
CLASSPATH ?= $(ANDROID_JAR):libs/kotlin-android-extensions.jar
BUILDTOOLS_VERSION ?= $(APILEVEL).0.0
EXTRA_PATHS ?=
PATHS ?= $(ANDROID_SDK)/build-tools/$(BUILDTOOLS_VERSION):$(EXTRA_PATHS)

KEYSTORE ?= crypto/sample.keystore
KOTLINC_ARGS ?= -Xplugin=libs/kotlin-android-extensions.jar -P plugin:org.jetbrains.kotlin.android:experimental=true -P plugin:org.jetbrains.kotlin.android.extensions:serialization=true
PREFIX ?= PATH="$(PATHS):$(PATH)"
CURL_CENTRAL ?= curl -fSSL --tlsv1.2 --progress-bar https://repo1.maven.org/maven2
CI_IMAGE ?= ghcr.io/sgammon/android-by-hand/ci
CI_IMAGE_ALPINE ?= ghcr.io/sgammon/android-by-hand/ci-alpine
DOCKER_BUILD ?= docker buildx build --attest type=provenance,mode=max --attest type=sbom

ifeq ($(COSIGN),yes)
COSIGN_CMD ?= cosign
else
COSIGN_CMD ?= @echo "cosign skipped: cosign"
endif

ifeq ($(USE_ELIDE),yes)
KOTLINC ?= $(ELIDE) kotlinc --
JAVAC ?= $(ELIDE) javac --
else
KOTLINC ?= kotlinc
JAVAC ?= javac
endif

all: prep libs build  ## Prepare deps and then build.

rebuild:  ## Clean built outputs and re-build.
	$(MAKE) clean
	sleep 1
	echo "-----------"
	$(MAKE) all

clean:  ## Clean built outputs (safe).
	rm -fr build .github/ci-img-alpine.tar

distclean: clean  ## Clean build outputs, dependencies, and crypto.
	rm -fr crypto libs

ifeq ($(SIGNING),yes)
prep: crypto
else
prep:  ## Prepare things like signing material.
endif

ifeq ($(SIGNING),yes)
build: libs build/classes/com/sample build/dex build/linked.apk build/signed.apk build/release.apk  ## Build all targets.
else
build: libs build/classes/com/sample build/dex build/linked.apk build/aligned.apk build/release.apk
endif

libs:  ## Install libraries from Maven in 'libs/'.
	mkdir -p libs
	$(CURL_CENTRAL)/org/jetbrains/kotlin/kotlin-android-extensions/$(KOTLIN_VERSION)/kotlin-android-extensions-$(KOTLIN_VERSION).jar > libs/kotlin-android-extensions.jar
	$(CURL_CENTRAL)/org/jetbrains/kotlin/kotlin-android-extensions/$(KOTLIN_VERSION)/kotlin-android-extensions-$(KOTLIN_VERSION).jar.sha1 > libs/kotlin-android-extensions.jar.sha1
	$(CURL_CENTRAL)/org/jetbrains/kotlin/kotlin-android-extensions-runtime/$(KOTLIN_VERSION)/kotlin-android-extensions-runtime-$(KOTLIN_VERSION).jar > libs/kotlin-android-extensions-runtime.jar
	$(CURL_CENTRAL)/org/jetbrains/kotlin/kotlin-android-extensions-runtime/$(KOTLIN_VERSION)/kotlin-android-extensions-runtime-$(KOTLIN_VERSION).jar.sha1 > libs/kotlin-android-extensions-runtime.jar.sha1
	echo "$$(cat libs/kotlin-android-extensions.jar.sha1 | xargs)  libs/kotlin-android-extensions.jar" | sha1sum -c
	echo "$$(cat libs/kotlin-android-extensions-runtime.jar.sha1 | xargs)  libs/kotlin-android-extensions-runtime.jar" | sha1sum -c
	@echo "Dependencies installed and verified."

build/classes:
	mkdir -p build/classes

build/classes/com/sample: build/classes
	$(PREFIX) $(KOTLINC) -d build/classes -classpath=$(CLASSPATH) src/main/java/MainActivity.kt

build/dex: build/classes/com/sample
	mkdir -p build/dex
	$(PREFIX) d8 --lib $(ANDROID_JAR) --output ./build/dex $(shell find build -name "*.class" | xargs)

build/resources.zip:
	$(PREFIX) aapt2 compile --dir ./src/main/res -o ./build/resources.zip

build/linked.apk: build/dex build/resources.zip
	mkdir -p ./build/generated ./build/assets/
	$(PREFIX) aapt2 link -I $(ANDROID_JAR) --manifest ./src/main/AndroidManifest.xml --java ./build/generated -o ./build/linked.apk ./build/resources.zip
	$(PREFIX) zip -j ./build/linked.apk ./build/dex/classes.dex
	$(PREFIX) zip -r ./build/linked.apk ./build/assets/

crypto:  ## Prepare signing material.
	mkdir -p crypto
	keytool -genkey -v -keystore $(KEYSTORE) -alias alias_name -keyalg RSA -keysize 2048 -validity 10000

build/signed.apk: build/aligned.apk
	$(PREFIX) apksigner sign --ks $(KEYSTORE) --ks-pass pass:changeit --out ./build/signed.apk ./build/aligned.apk

build/aligned.apk: build/linked.apk
	$(PREFIX) zipalign -p -f -v 4 ./build/linked.apk ./build/aligned.apk

ifeq ($(SIGNING),yes)
build/release.apk: build/signed.apk build/aligned.apk
	cp -fv ./build/signed.apk ./build/release.apk
	@echo "Release APK is ready: ./build/release.apk"
	@-du -h ./build/release.apk
else
build/release.apk: build/aligned.apk
	cp -fv ./build/aligned.apk ./build/release.apk
	@echo "Release APK is ready (UNSIGNED): ./build/release.apk"
	@-du -h ./build/release.apk
endif

ci-image:  ## Build the CI image.
	$(DOCKER_BUILD) --push -t $(CI_IMAGE):latest -f ./.github/scripts/Dockerfile.ubuntu ./.github/scripts
	$(COSIGN_CMD) sign $$(docker inspect --format='{{index .RepoDigests 0}}' $(CI_IMAGE):latest)

ci-image-alpine:  ## Build the CI image (Alpine).
	apko build .github/ci-img-alpine.yaml $(CI_IMAGE_ALPINE):latest ./.github/ci-img-alpine.tar
	docker load < ./.github/ci-img-alpine.tar
	$(DOCKER_BUILD) -t $(CI_IMAGE_ALPINE)-runner:latest-amd64 -f ./.github/scripts/Dockerfile.alpine ./.github/scripts
	docker push $(CI_IMAGE_ALPINE):latest-amd64
	docker push $(CI_IMAGE_ALPINE):latest-arm64
	docker push $(CI_IMAGE_ALPINE)-runner:latest-amd64
	$(COSIGN_CMD) sign $$(docker inspect --format='{{index .RepoDigests 0}}' $(CI_IMAGE_ALPINE):latest-amd64)
	$(COSIGN_CMD) sign $$(docker inspect --format='{{index .RepoDigests 0}}' $(CI_IMAGE_ALPINE):latest-arm64)
	$(COSIGN_CMD) sign $$(docker inspect --format='{{index .RepoDigests 0}}' $(CI_IMAGE_ALPINE)-runner:latest-amd64)

ci-image-inspect:  ## Inspect the Ubuntu CI image.
	dive ghcr.io/sgammon/android-by-hand/ci:latest

ci-image-alpine-inspect:  ## Inspect the Alpine CI image.
	dive ghcr.io/sgammon/android-by-hand/ci-alpine-runner:latest-amd64

help:  ## Show this help text ('make help').
	$(info Android by Hand:)
	@grep -E '^[a-z1-9A-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

.PHONY: build prep
