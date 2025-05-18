#!/bin/bash

set -e

export ELIDE_VERSION="1.0.0-beta2"

echo "Installing Elide..."
curl -sSL --tlsv1.2 elide.sh | bash -s - -- --install-rev=${ELIDE_VERSION} --debug --verbose
echo "Elide installed."
