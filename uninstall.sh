#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════
# Pulse Monitoring — Uninstaller
# Menghapus service systemd + binary + data.
# Jalankan:  sudo bash uninstall.sh
# ═══════════════════════════════════════════════════════════════════
set -euo pipefail

BIN_PATH="/usr/local/bin/pulse"
DATA_DIR="/etc/pulse"
INSTALL_DIR="/opt/pulse"
SERVICE="pulse.service"

C_R="\e[31m"; C_Y="\e[33m"; C_G="\e[32m"; C_0="\e[0m"

[ "$(id -u)" -eq 0 ] || { echo -e "${C_R}Jalankan sebagai root.${C_0}"; exit 1; }

echo -e "${C_Y}Yang akan dihapus:${C_0}"
echo "  - Service systemd : ${SERVICE}"
echo "  - Binary          : ${BIN_PATH}"
echo "  - Data            : ${DATA_DIR}"
echo "  - Install dir     : ${INSTALL_DIR}"
read -r -p "Lanjutkan? [y/N]: " ans
[ "${ans,,}" = "y" ] || { echo "Dibatalkan."; exit 0; }

systemctl stop ${SERVICE} 2>/dev/null || true
systemctl disable ${SERVICE} 2>/dev/null || true
rm -f /etc/systemd/system/${SERVICE}
systemctl daemon-reload
rm -f "${BIN_PATH}"
rm -rf "${DATA_DIR}" "${INSTALL_DIR}"

echo -e "${C_G}[OK]${C_0} Pulse Monitoring telah dihapus."