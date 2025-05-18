ANDROID_SDK ?= $(ANDROID_HOME)
APILEVEL ?= 34
KOTLIN_VERSION ?= 2.1.21
USE_ELIDE ?= no

ANDROID_JAR ?= $(ANDROID_SDK)/platforms/android-$(APILEVEL)/android.jar
CLASSPATH ?= $(ANDROID_JAR):libs/kotlin-android-extensions.jar
BUILDTOOLS_VERSION ?= $(APILEVEL).0.0
PATHS ?= $(ANDROID_SDK)/build-tools/$(BUILDTOOLS_VERSION)

KEYSTORE ?= crypto/sample.keystore
KOTLINC_ARGS ?= -Xplugin=libs/kotlin-android-extensions.jar -P plugin:org.jetbrains.kotlin.android:experimental=true -P plugin:org.jetbrains.kotlin.android.extensions:serialization=true
PREFIX ?= PATH="$(PATHS):$(PATH)"
CURL_JAR ?= curl -fSSL --progress-bar https://repo1.maven.org/maven2
CI_IMAGE ?= ghcr.io/sgammon/android-by-hand/ci

ifeq ($(USE_ELIDE),yes)
KOTLINC ?= elide kotlinc --
JAVAC ?= elide javac
else
KOTLINC ?= kotlinc
JAVAC ?= javac
endif

all: prep libs build

rebuild:
	$(MAKE) clean
	sleep 1
	echo "-----------"
	$(MAKE) all

clean:
	rm -fr build

distclean: clean
	rm -fr crypto libs

prep: crypto

build: libs build/classes/com/sample build/dex build/linked.apk build/signed.apk build/release.apk

libs:
	mkdir -p libs
	$(CURL_JAR)/org/jetbrains/kotlin/kotlin-android-extensions/$(KOTLIN_VERSION)/kotlin-android-extensions-$(KOTLIN_VERSION).jar > libs/kotlin-android-extensions.jar
	$(CURL_JAR)/org/jetbrains/kotlin/kotlin-android-extensions-runtime/$(KOTLIN_VERSION)/kotlin-android-extensions-runtime-$(KOTLIN_VERSION).jar > libs/kotlin-android-extensions-runtime.jar

build/classes:
	mkdir -p build/classes

build/classes/com/sample: build/classes
	$(PREFIX) $(KOTLINC) -d build/classes -classpath $(CLASSPATH) src/main/java/MainActivity.kt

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

crypto:
	mkdir -p crypto
	keytool -genkey -v -keystore $(KEYSTORE) -alias alias_name -keyalg RSA -keysize 2048 -validity 10000

build/signed.apk: build/linked.apk
	$(PREFIX) apksigner sign --ks $(KEYSTORE) --ks-pass pass:changeit --out ./build/signed.apk ./build/linked.apk

build/release.apk: build/signed.apk
	$(PREFIX) zipalign -p -f -v 4 ./build/signed.apk ./build/release.apk

ci-image:
	docker buildx build --push -t $(CI_IMAGE):latest ./.github/scripts

.PHONY: build prep
