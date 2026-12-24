# Kelsier-specific just recipes
# Run with: ujust <recipe-name>
# Shared recipes (bw-unlock, install-chezmoi, setup-mounts, etc.) live in 50-common.just

# ── Full first-boot setup ─────────────────────────────────────────────────────

[group('kelsier')]
setup-kelsier:
    #!/usr/bin/env bash
    set -euo pipefail
    echo ""
    echo "=== Kelsier first-boot setup ==="
    echo ""
    ujust install-bw-cli
    ujust bw-unlock
    ujust setup-sudoers
    ujust install-ssh-keys
    ujust setup-mounts
    ujust setup-local-disks
    ujust install-chezmoi
    ujust install-konsave
    ujust konsave-import "uBlue Bazzite"
    ujust setup-wallpaper
    ujust setup-avatar
    ujust toggle-user-motd
    ujust bw-lock
    echo ""
    echo "=== Done! Manual steps still needed: ==="
    echo "  1. ujust enable-wol  (desktop/wired only)"
    echo "  2. Log out and back in to activate zsh"
    echo ""

# ── Game streaming host (Sunshine vs Polaris) ─────────────────────────────────
# Both use the same GameStream ports, so only one can run at a time.

[group('kelsier')]
toggle-game-stream host="":
    #!/usr/bin/env bash
    set -euo pipefail
    host="{{ host }}"
    if [ -z "$host" ]; then
        current=sunshine
        if systemctl --user is-active --quiet polaris; then current=polaris; fi
        echo "Current game stream host: $current"
        PS3="Switch to: "
        select host in polaris sunshine; do break; done
    fi
    sunshine_units=$(systemctl --user list-unit-files --no-legend '*unshine*.service' | awk '{print $1}')
    case "$host" in
      polaris)
        for u in $sunshine_units; do systemctl --user disable --now "$u" || true; done
        sudo -H polaris --setup-host
        systemctl --user enable --now polaris
        echo "Polaris running: https://localhost:47990/"
        ;;
      sunshine)
        systemctl --user disable --now polaris || true
        for u in $sunshine_units; do systemctl --user enable --now "$u"; done
        ;;
      *)
        echo "usage: ujust toggle-game-stream polaris|sunshine"; exit 1 ;;
    esac
