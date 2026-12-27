#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

sudo dnf install -y ansible gum git
ansible-galaxy collection install -r requirements.yaml

echo "Done. Run: ./bin/setup"
