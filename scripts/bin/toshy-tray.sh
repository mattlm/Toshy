#!/usr/bin/env bash


# Start Toshy GUI app after activating venv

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


# Set the process name for the Toshy Tray app launcher process
# echo "toshy-tray-stub" > /proc/$$/comm
# REMOVING: This seems to confuse systemd and cause error messages in the journal

# Resolve and activate the Toshy Python runtime (venv or external)
# shellcheck disable=SC1091
source "$HOME/.config/toshy/scripts/toshy-runtime-env.sh" || exit 1
if [[ -e "${TOSHY_RUNTIME_DIR}/headless" ]]; then
    echo "The Toshy runtime in use is headless (no tray icon / preferences app"
    echo "dependencies), so the tray icon can't run. The keymapper doesn't need it;"
    echo "see 'toshy-services-status' and the other toshy-* terminal commands."
    echo "Runtime: ${TOSHY_RUNTIME_DIR}"
    exit 1
fi

# Seems to be unreliable to get program name to become "toshy-tray-app" but
# it works sometimes.
# The 'exec' should at least reduce some RAM usage by replacing this shell.
exec "${TOSHY_PYTHON}" "$HOME/.config/toshy/toshy_tray.py"
