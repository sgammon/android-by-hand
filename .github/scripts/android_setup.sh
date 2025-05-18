#!/bin/bash

set -e

source ./android_config.sh

# ----- Android CLI Tools

echo "Setting up Android CLI Tools..."
curl -fSSL --tlsv1.2 --progress-bar "https://dl.google.com/android/repository/commandlinetools-linux-${CLITOOLS_VERSION}.zip"
echo "Unpacking Android CLI Tools..."
mkdir -p /opt/android/sdk
unzip commandlinetools-linux-${CLITOOLS_VERSION}.zip -d /opt/android/sdk
rm commandlinetools-linux-${CLITOOLS_VERSION}.zip
mv /opt/android/sdk/cmdline-tools /opt/android/sdk/cmdline-tools-latest
mkdir -p /opt/android/sdk/cmdline-tools
mv /opt/android/sdk/cmdline-tools-latest /opt/android/sdk/cmdline-tools/latest

# ---- Android Platform Tools

echo "Setting up Android Tools..."
curl -fSSL --tlsv1.2 --progress-bar https://dl.google.com/android/repository/platform-tools_r${TOOLS_VERSION}-${TOOLS_PLATFORM}.zip
echo "Unpacking Android Tools..."
mkdir -p /opt/android/sdk
unzip platform-tools_r${TOOLS_VERSION}-${TOOLS_PLATFORM}.zip -d /opt/android/sdk
rm platform-tools_r${TOOLS_VERSION}-${TOOLS_PLATFORM}.zip

export PATH=/opt/kotlinc/bin:/opt/android/sdk/cmdline-tools/latest/bin:/opt/android/sdk/platform-tools:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export ANDROID_HOME=/opt/android/sdk

# ---- SDKManager installations

echo "Persisting environment variables..."

echo "ANDROID_HOME=$ANDROID_HOME" >> /etc/environment
echo "ANDROID_SDK_ROOT=$ANDROID_HOME" >> /etc/environment
echo "ANDROID_APILEVEL=$ANDROID_APILEVEL" >> /etc/environment
echo "STUDIO_VERSION=$STUDIO_VERSION" >> /etc/environment
echo "CLITOOLS_VERSION=$CLITOOLS_VERSION" >> /etc/environment
echo "TOOLS_VERSION=$TOOLS_VERSION" >> /etc/environment
echo "TOOLS_PLATFORM=$TOOLS_PLATFORM" >> /etc/environment
echo "PATH=$PATH" >> /etc/environment
. /etc/environment
echo "source /etc/environment" >> ~/.bashrc

echo "Installing Android SDK components..."

yes y | sdkmanager --sdk_root=/opt/android/sdk --verbose --install \
    "platforms;android-${ANDROID_APILEVEL}" \
    "build-tools;${TOOLS_VERSION}" \
    "platform-tools";

# ---- Android SDK

if [ "$ENABLE_SDK" = "false" ]; then
    echo "Skipping Android SDK setup as ENABLE_SDK is set to false."
    exit 0
fi

echo "Setting up Android SDK (API Level ${ANDROID_APILEVEL})..."
curl -fSSL --tlsv1.2 --progress-bar https://redirector.gvt1.com/edgedl/android/studio/ide-zips/${STUDIO_VERSION}/android-studio-${STUDIO_VERSION}-${TOOLS_PLATFORM}.tar.gz
echo "${ANDROID_SDK_SHA256}  android-studio-${STUDIO_VERSION}-${TOOLS_PLATFORM}.tar.gz" | sha256sum -c -
if [ $? -ne 0 ]; then
    echo "SHA256 checksum verification failed!"
    exit 1
fi
echo "Unpacking Android SDK..."
mkdir -p /opt/android/sdk
tar -xzf android-studio-${STUDIO_VERSION}-${TOOLS_PLATFORM}.tar.gz -C /opt/android/sdk --strip-components=1
rm android-studio-${STUDIO_VERSION}-${TOOLS_PLATFORM}.tar.gz
