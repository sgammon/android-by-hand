#!/bin/bash

set -e

source ./config.sh

echo "Installing Kotlin (version $KOTLIN_VERSION)..."
mkdir -p /opt/kotlinc
curl -fSSL --tlsv1.2 --progress-bar https://github.com/JetBrains/kotlin/releases/download/v${KOTLIN_VERSION}/kotlin-compiler-${KOTLIN_VERSION}.zip > kotlin-compiler-${KOTLIN_VERSION}.zip

echo "Verifying Kotlin checksum..."
echo "${KOTLIN_HASH}  kotlin-compiler-${KOTLIN_VERSION}.zip" | sha256sum -c -
if [ $? -ne 0 ]; then
    echo "SHA256 checksum verification failed!"
    exit 1
fi

echo "Kotlin checksum verified."
echo "Unpacking Kotlin..."
rm -rf /opt/kotlinc/*
unzip kotlin-compiler-${KOTLIN_VERSION}.zip -d /opt
echo "KOTLIN_HOME=/opt/kotlinc" >> /etc/environment
rm kotlin-compiler-${KOTLIN_VERSION}.zip
echo "Kotlin ready."
