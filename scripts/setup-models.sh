#!/bin/bash
# Downloads the VohoModel (name/word detection Core ML model) into the project.
# The model is too large for git (>100 MB), so it is hosted as a GitHub Release asset.
# Usage: ./scripts/setup-models.sh
set -euo pipefail

MODEL_URL="https://github.com/re1k/SoundDetectionApp/releases/download/VohoModel-v1/VohoModel.zip"
MODEL_SHA256="da2e80841089dad58660d1b2dc63273b726ef85a0c9816cb758423000e2c1328"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="$ROOT/SoundDetectionApp"

if [ -d "$DEST/VohoModel/TextDecoder.mlmodelc" ]; then
    echo "VohoModel already installed at $DEST/VohoModel"
    exit 0
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading VohoModel (~425 MB)..."
curl -fL --progress-bar -o "$TMP/VohoModel.zip" "$MODEL_URL"

echo "Verifying checksum..."
echo "$MODEL_SHA256  $TMP/VohoModel.zip" | shasum -a 256 -c -

echo "Unzipping..."
ditto -x -k "$TMP/VohoModel.zip" "$DEST"

echo "Done. VohoModel installed at $DEST/VohoModel"
