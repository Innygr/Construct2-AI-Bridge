#!/usr/bin/env bash
set -euo pipefail

# Install the AI Bridge SDK plugin into the active Wine user's Construct 2
# per-user addon directory. Existing copies are backed up, never overwritten silently.

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$SCRIPT_DIR/AI_Bridge"
WINEPREFIX="${WINEPREFIX:-$HOME/.wine}"
USERS_DIR="$WINEPREFIX/drive_c/users"

if [[ ! -f "$SOURCE/edittime.js" || ! -f "$SOURCE/runtime.js" || ! -f "$SOURCE/common.js" ]]; then
    echo "ERROR: AI_Bridge plugin files were not found beside this script." >&2
    exit 1
fi

if [[ ! -d "$USERS_DIR" ]]; then
    echo "ERROR: Wine users directory not found: $USERS_DIR" >&2
    echo "Set WINEPREFIX to the prefix Construct 2 uses." >&2
    exit 1
fi

if [[ -n "${WINE_USER:-}" ]]; then
    WINDOWS_USER="$WINE_USER"
else
    WINDOWS_USER=""
    while IFS= read -r candidate; do
        if [[ -d "$candidate/AppData/Roaming/Construct2" ]]; then
            if [[ -n "$WINDOWS_USER" ]]; then
                echo "More than one Wine user has Construct 2 data." >&2
                echo "Re-run with WINE_USER set to the correct folder name." >&2
                exit 1
            fi
            WINDOWS_USER="$(basename "$candidate")"
        fi
    done < <(find "$USERS_DIR" -mindepth 1 -maxdepth 1 -type d -print)
    WINDOWS_USER="${WINDOWS_USER:-$USER}"
fi

ADDON_ROOT="$USERS_DIR/$WINDOWS_USER/AppData/Roaming/Construct2/plugins"
DEST="$ADDON_ROOT/AI_Bridge"

mkdir -p "$ADDON_ROOT"

if [[ -e "$DEST" ]]; then
    BACKUP="$DEST.backup.$(date +%Y%m%d-%H%M%S)"
    echo "Backing up existing plugin to: $BACKUP"
    cp -a "$DEST" "$BACKUP"
fi

mkdir -p "$DEST"
cp -a "$SOURCE/." "$DEST/"

echo
echo "AI Bridge installed to:"
echo "$DEST"
echo
echo "Close and reopen Construct 2, then use Insert New Object and search for AI Bridge."
