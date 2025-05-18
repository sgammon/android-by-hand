#!/bin/bash

export ELIDE_VERSION="1.0.0-beta3-rc2"

echo "Installing Elide..."
curl -sSL --tlsv1.2 elide.sh | bash -s - -- --install-rev=${ELIDE_VERSION} --install-dir=/opt/elide
echo "Elide installed."
