#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
"$ROOT_DIR/Scripts/build-app.sh" debug
open "$ROOT_DIR/dist/Agora.app"
