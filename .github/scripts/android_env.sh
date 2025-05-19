#!/bin/bash

set -e

source ./config.sh

echo "Testing local Android SDK..."
sdkmanager --list

echo "Android SDK setup complete."
