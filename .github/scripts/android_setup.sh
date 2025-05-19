#!/bin/bash

set -e

source ./config.sh

# ----- Fail if JAVA_HOME isn't set

if [ -z "$JAVA_HOME" ]; then
    echo "JAVA_HOME is not set. Please set it to the path of your Java installation."
    exit 1
fi

# ----- Android CLI Tools

echo "Setting up Android CLI Tools..."
curl -fSSL --tlsv1.2 --progress-bar "https://dl.google.com/android/repository/commandlinetools-linux-${CLITOOLS_VERSION}.zip" > commandlinetools-linux-${CLITOOLS_VERSION}.zip
echo "Verifying Android CLI Tools checksum..."
echo "$CLITOOLS_HASH commandlinetools-linux-${CLITOOLS_VERSION}.zip" | sha256sum -c -
if [ $? -ne 0 ]; then
    echo "SHA256 checksum verification failed!"
    exit 1
fi
echo "Unpacking Android CLI Tools..."
mkdir -p /opt/android/sdk
unzip commandlinetools-linux-${CLITOOLS_VERSION}.zip -d /opt/android/sdk
rm commandlinetools-linux-${CLITOOLS_VERSION}.zip
mv /opt/android/sdk/cmdline-tools /opt/android/sdk/cmdline-tools-latest
mkdir -p /opt/android/sdk/cmdline-tools
mv /opt/android/sdk/cmdline-tools-latest /opt/android/sdk/cmdline-tools/latest

# ---- Android Platform Tools

echo "Setting up Android Tools..."
curl -fSSL --tlsv1.2 --progress-bar https://dl.google.com/android/repository/platform-tools_r${TOOLS_VERSION}-${TOOLS_PLATFORM}.zip > platform-tools_r${TOOLS_VERSION}-${TOOLS_PLATFORM}.zip
echo "Verifying Android Tools checksum..."
echo "$TOOLS_HASH platform-tools_r${TOOLS_VERSION}-${TOOLS_PLATFORM}.zip" | sha256sum -c -
if [ $? -ne 0 ]; then
    echo "SHA256 checksum verification failed!"
    exit 1
fi
echo "Unpacking Android Tools..."
mkdir -p /opt/android/sdk
unzip platform-tools_r${TOOLS_VERSION}-${TOOLS_PLATFORM}.zip -d /opt/android/sdk
rm platform-tools_r${TOOLS_VERSION}-${TOOLS_PLATFORM}.zip

export PATH=/opt/kotlinc/bin:$JAVA_HOME/bin:/opt/android/sdk/cmdline-tools/latest/bin:/opt/android/sdk/build-tools/${TOOLS_VERSION}:/opt/android/sdk/platform-tools:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export ANDROID_HOME=/opt/android/sdk

# ---- SDKManager installations

echo "Persisting environment variables..."

echo "ANDROID_HOME=$ANDROID_HOME" >> /etc/environment
echo "ANDROID_SDK_ROOT=$ANDROID_HOME" >> /etc/environment
echo "ANDROID_APILEVEL=$ANDROID_APILEVEL" >> /etc/environment
echo "CLITOOLS_VERSION=$CLITOOLS_VERSION" >> /etc/environment
echo "TOOLS_VERSION=$TOOLS_VERSION" >> /etc/environment
echo "TOOLS_PLATFORM=$TOOLS_PLATFORM" >> /etc/environment
echo "JAVA_HOME=$JAVA_HOME" >> /etc/environment
echo "PATH=$PATH" >> /etc/environment
. /etc/environment
echo "source /etc/environment" >> ~/.bashrc

echo "Installing Android SDK components..."

yes y | sdkmanager --sdk_root=/opt/android/sdk --verbose --install \
    "platforms;android-${ANDROID_APILEVEL}" \
    "build-tools;${TOOLS_VERSION}";
