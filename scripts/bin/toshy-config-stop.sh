#!/usr/bin/env bash


# Stop the Toshy manual script

# Check if the script is being run as root
if [[ $EUID -eq 0 ]]; then
    echo "This script must not be run as root"
    exit 1
fi

# Check if $USER and $HOME environment variables are not empty
if [[ -z $USER ]] || [[ -z $HOME ]]; then
    echo "\$USER and/or \$HOME environment variables are not set. We need them."
    exit 1
fi

echo "Stopping Toshy manual config script..."

pkill -f "/bin/keyszer"
# Only a Python interpreter running the keymapper (system, venv, or Nix-wrapped
# 'bin/.xwaykeyz-wrapped'), not any process whose arguments mention the path
pkill -f '^[^ ]*python[0-9.]* [^ ]*/bin/\.?xwaykeyz(-wrapped)?( |$)'
pkill -f "toshy-config-start"
# This also kills config process of systemd service. Should avoid:
# pkill -f "toshy_config"
