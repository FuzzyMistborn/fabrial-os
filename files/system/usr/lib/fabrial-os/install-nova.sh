#!/usr/bin/env bash
set -euo pipefail

VERSION="1.5.0.1"
BUNDLE="Nova-Linux-x86_64-alpha.flatpak"
BASE_URL="https://github.com/papi-ux/nova/releases/download/v${VERSION}"
WORK_DIR=$(mktemp -d)

trap 'rm -rf "${WORK_DIR}"' EXIT

echo "-- Installing Nova ${VERSION} --"

curl -fsSL -o "${WORK_DIR}/${BUNDLE}" "${BASE_URL}/${BUNDLE}"
curl -fsSL -o "${WORK_DIR}/${BUNDLE}.sha256" "${BASE_URL}/${BUNDLE}.sha256"
(cd "${WORK_DIR}" && sha256sum -c "${BUNDLE}.sha256")

# Nova runs on the KDE Platform runtime (Flathub)
flatpak install --system --noninteractive flathub org.kde.Platform//6.10
flatpak install --system --noninteractive --bundle "${WORK_DIR}/${BUNDLE}"

echo "Done: Nova ${VERSION} installed (app id com.papi_ux.Nova)"
