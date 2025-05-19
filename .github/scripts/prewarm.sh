#!/bin/bash

set -e

source ./config.sh

# ----- Fail if JAVA_HOME isn't set

if [ -z "$JAVA_HOME" ]; then
    echo "JAVA_HOME is not set. Please set it to the path of your Java installation."
    exit 1
fi

# ----- Fail if ANDROID_HOME isn't set

if [ -z "$ANDROID_HOME" ]; then
    echo "ANDROID_HOME is not set. Please set it to the path of your Android SDK installation."
    exit 1
fi

BASE_ARGS="-XX:+UnlockExperimentalVMOptions -XX:SharedArchiveFile=$JAVA_HOME/lib/server/classes_coh.jsa -XX:+UseG1GC -XX:+UseCompactObjectHeaders -Xlog:cds"

# ----- Generate shared CDS archive.
echo "Generating shared CDS archive..."
java $BASE_ARGS -Xshare:dump;

# ----- Generate AOT archives for tooling.
RECORD_OPTIONS="-XX:AOTMode=record -XX:AOTConfiguration=/all.aotconf"
CREATE_OPTIONS="-XX:AOTMode=create -XX:AOTConfiguration=/all.aotconf"

echo "Generating AOT archives for tooling..."
JAVA_OPTS="$RECORD_OPTIONS" JAVA_TOOL_OPTIONS="$RECORD_OPTIONS" d8 --version;
JAVA_OPTS="$CREATE_OPTIONS -XX:AOTCache=/opt/android/d8.aot" JAVA_TOOL_OPTIONS="$CREATE_OPTIONS -XX:AOTCache=/opt/android/d8.aot" d8 --version;
