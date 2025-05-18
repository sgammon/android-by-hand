#!/bin/bash

source ./android_config.sh

# echo "export ANDROID_HOME=/opt/android-tools" >> $GITHUB_ENV
# echo "export ANDROID_SDK_ROOT=/opt/android-sdk" >> $GITHUB_ENV
# echo "export PATH=\$PATH:/opt/android-sdk/cmdline-tools/latest/bin" >> $GITHUB_ENV
# echo "export PATH=\$PATH:/opt/android-sdk/platform-tools" >> $GITHUB_ENV
# echo "export PATH=\$PATH:/opt/android-sdk/tools" >> $GITHUB_ENV
# echo "export PATH=\$PATH:/opt/android-sdk/emulator" >> $GITHUB_ENV
# echo "export PATH=\$PATH:/opt/android-sdk/tools/bin" >> $GITHUB_ENV
# echo "export PATH=\$PATH:/opt/android-sdk/build-tools/${TOOLS_VERSION}" >> $GITHUB_ENV
echo "Testing local Android SDK..."
sdkmanager --list
sdkmanager --install "platforms;android-${ANDROID_APILEVEL}" "build-tools;${TOOLS_VERSION}" "emulator" "platform-tools" "cmdline-tools;latest"
echo "Android SDK setup complete."

if [ "$ENABLE_SDK" = "false" ]; then
    echo "Skipping Android SDK setup as ENABLE_SDK is set to false."
    exit 0
fi
