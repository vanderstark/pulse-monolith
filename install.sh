#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════
# Pulse Monitoring — Installer Monolith Ubuntu 24.04
# Tanpa Docker. Download binary resmi + systemd service.
#
# Jalankan:  sudo bash install.sh
# ═══════════════════════════════════════════════════════════════════
set -euo pipefail

PULSE_VERSION="${PULSE_VERSION:-v6.1.2}"
DOWNLOAD_URL="https://github.com/rcourtman/Pulse/releases/download/${PULSE_VERSION}/pulse-${PULSE_VERSION}-linux-amd64.tar.gz"
BIN_PATH="/usr/local/bin/pulse"
DATA_DIR="/etc/pulse"
SERVICE="pulse.service"
INSTALL_DIR="/opt/pulse"

C_G="\e[32m"; C_Y="\e[33m"; C_R="\e[31m"; C_B="\e[34m"; C_0="\e[0m"
info()  { echo -e "${C_B}[INFO]${C_0}  $*"; }
ok()    { echo -e "${C_G}[OK]${C_0}    $*"; }
warn()  { echo -e "${C_Y}[WARN]${C_0}  $*"; }
err()   { echo -e "${C_R}[ERROR]${C_0} $*"; exit 1; }

[ "$(id -u)" -eq 0 ] || err "Jalankan sebagai root: sudo bash install.sh"

info "Instalasi Pulse Monitoring v${PULSE_VERSION} (Ubuntu 24.04, tanpa Docker)"

# ── 1. Cek arsitektur ─────────────────────────────────────────────
ARCH="$(uname -m)"
[ "$ARCH" = "x86_64" ] || warn "Arsitektur '$ARCH' — script ini untuk amd64. Unduh manual dari GitHub Releases untuk arsitektur lain."

# ── 2. Download binary ────────────────────────────────────────────
info "Mengunduh Pulse v${PULSE_VERSION} (amd64)..."
mkdir -p "${INSTALL_DIR}"
curl -fsSL "${DOWNLOAD_URL}" -o "${INSTALL_DIR}/pulse.tar.gz" || err "Gagal download. Cek PULSE_VERSION / koneksi."
tar -xzf "${INSTALL_DIR}/pulse.tar.gz" -C "${INSTALL_DIR}" || err "Gagal ekstrak arsip."

# ── 3. Pasang binary ──────────────────────────────────────────────
ok "Memasang binary ke ${BIN_PATH}"
install -m 0755 "${INSTALL_DIR}/bin/pulse" "${BIN_PATH}" || err "Gagal install binary (pastikan isi tar.gz punya bin/pulse)."
pulse version || warn "Binary tidak menjawab 'version' (beberapa build tidak punya subcommand)."

# ── 4. Systemd service ────────────────────────────────────────────
info "Memasang systemd service..."
mkdir -p "${DATA_DIR}"
cat > /etc/systemd/system/${SERVICE} << EOF
[Unit]
Description=Pulse Monitoring
After=network.target

[Service]
Type=simple
ExecStart=${BIN_PATH}
Restart=always
RestartSec=10
Environment=PULSE_DATA_DIR=${DATA_DIR}

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now ${SERVICE}

# ── 5. Verifikasi ─────────────────────────────────────────────────
sleep 3
if curl -sf http://127.0.0.1:7655 >/dev/null 2>&1; then
  ok "Service aktif → http://127.0.0.1:7655"
else
  warn "Belum merespons (mungkin butuh lebih lama). Cek: journalctl -u ${SERVICE} -e"
fi

IP=$(hostname -I 2>/dev/null | awk '{print $1}')
ok "Akses dari LAN:  http://${IP}:7655"
echo
echo "  ── Bootstrap token (untuk setup awal) ──"
echo "  sudo pulse bootstrap-token"
echo
echo "  ── Management ──────────────────────────────"
echo "  sudo systemctl status ${SERVICE}"
echo "  sudo systemctl restart ${SERVICE}"
echo "  sudo journalctl -u ${SERVICE} -f"
echo "  ────────────────────────────────────────────"