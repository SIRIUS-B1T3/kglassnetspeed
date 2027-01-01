#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="${ROOT_DIR}/build"
VERSION="$(python3 -c "import json; print(json.load(open('${ROOT_DIR}/metadata.json'))['KPlugin']['Version'])")"

cmake -S "${ROOT_DIR}" -B "${BUILD_DIR}" -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build "${BUILD_DIR}"

mkdir -p "${ROOT_DIR}/dist"
OUT_PKG="${ROOT_DIR}/dist/kglassnetspeed-v${VERSION}.plasmoid"
rm -f "${OUT_PKG}"

cd "${ROOT_DIR}"
zip -r "${OUT_PKG}" metadata.json LICENSE contents/
echo "Paket hazir: ${OUT_PKG}"
