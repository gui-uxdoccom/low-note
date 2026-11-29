#!/bin/zsh
# Builds Low Note, copies it into the Applications folder, and opens it.
# Run it again after updating the code to replace the installed copy.
set -e
cd "$(dirname "$0")"

./build.sh

DEST="/Applications/Low Note.app"
LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"

# Quit a running copy so it can be replaced.
pkill -x LowNote 2>/dev/null || true
sleep 1

rm -rf "$DEST"
ditto "build/Low Note.app" "$DEST"

# Leave macOS with one registered copy, so Spotlight and notifications
# always point at the installed app and not at the build folder.
"$LSREGISTER" -u "build/Low Note.app" >/dev/null 2>&1 || true
"$LSREGISTER" -f "$DEST"

open "$DEST"
echo "Installed and opened $DEST"
