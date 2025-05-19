#!/bin/bash

set -e

source ./config.sh

# elide only ships amd64 for now
if [[ "$(uname -m)" != "x86_64" ]]; then
    echo "Elide only supports x86_64 architecture. Exiting."
    exit 0
fi

echo "Installing Elide..."
curl -sSL --tlsv1.2 elide.sh | bash -s - -- --install-rev=${ELIDE_VERSION} --debug --verbose
echo "Elide installed."
