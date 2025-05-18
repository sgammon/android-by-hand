#!/bin/bash

set -e

export KOTLIN_VERSION="2.1.20"
export KOTLIN_HASH="a118197b0de55ffab2bc8d5cd03a5e39033cfb53383d6931bc761dec0784891a"

echo "Installing Kotlin (version $KOTLIN_VERSION)..."
mkdir -p /opt/kotlinc
curl -fSSL --tlsv1.2 --progress-bar https://github.com/JetBrains/kotlin/releases/download/v${KOTLIN_VERSION}/kotlin-compiler-${KOTLIN_VERSION}.zip

echo "Verifying Kotlin checksum..."
echo "${KOTLIN_HASH}  kotlin-compiler-${KOTLIN_VERSION}.zip" | sha256sum -c -
if [ $? -ne 0 ]; then
    echo "SHA256 checksum verification failed!"
    exit 1
fi

echo "Kotlin checksum verified."
echo "Unpacking Kotlin..."
rm -rf /opt/kotlinc/*
unzip kotlin-compiler-2.1.20.zip -d /opt
rm kotlin-compiler-${KOTLIN_VERSION}.zip
echo "Kotlin ready."
