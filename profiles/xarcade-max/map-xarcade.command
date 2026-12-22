#!/bin/bash
# macOS: double-click to run the X-Arcade mapper in Terminal.
"$(dirname "$0")/map-xarcade.sh" "$@"
echo; read -n1 -rsp "Press any key to close..."
