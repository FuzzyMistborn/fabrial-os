#!/usr/bin/env bash
set -oue pipefail

VERSION="0.4.83"
APPIMAGE="Frame-Control-linux-x86_64.AppImage"
BASE_URL="https://github.com/saphid/frame-control/releases/download/v${VERSION}"
INSTALL_DIR="/usr/lib/frame-control"
WORK_DIR=$(mktemp -d)

trap 'rm -rf "${WORK_DIR}"' EXIT

echo "-- Installing Frame Control ${VERSION} --"

cd "${WORK_DIR}"
curl -fsSL -O "${BASE_URL}/${APPIMAGE}"
curl -fsSL -O "${BASE_URL}/SHA256SUMS"
sha256sum -c --ignore-missing SHA256SUMS

# Extract rather than run the AppImage directly, so FUSE isn't required
chmod +x "${APPIMAGE}"
"./${APPIMAGE}" --appimage-extract > /dev/null

install -d "${INSTALL_DIR}"
cp -a squashfs-root/. "${INSTALL_DIR}/"
chmod -R a+rX "${INSTALL_DIR}"

# Launch the binary directly (not AppRun) so Electron keeps its sandbox
cat > /usr/bin/frame-control <<WRAPPER
#!/bin/sh
exec ${INSTALL_DIR}/frame-control "\$@"
WRAPPER
chmod 755 /usr/bin/frame-control

# Desktop entry and icons
sed -E 's|^Exec=.*|Exec=/usr/bin/frame-control %U|' squashfs-root/frame-control.desktop \
    > /usr/share/applications/frame-control.desktop
chmod 644 /usr/share/applications/frame-control.desktop
cp -a squashfs-root/usr/share/icons/hicolor/. /usr/share/icons/hicolor/

echo "Done: Frame Control ${VERSION} installed"
