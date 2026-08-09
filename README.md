# 📡 PULSE — Monitoring Infrastruktur (Monolith Ubuntu 24.04)

> **Pulse** adalah platform monitoring self-hosted untuk **Proxmox VE/PBS, Docker, Kubernetes, TrueNAS, dan server fisik** — dengan **AI Patrol** yang mendeteksi kegagalan diam-diam sebelum jadi masalah besar.
>
> **Repo ini = versi MONOLITH (tanpa Docker)** — binary resmi + systemd service, untuk Ubuntu 24.04.

---

## 📋 Daftar Isi

1. [Apa itu Pulse?](#-apa-itu-pulse)
2. [Kebutuhan Server](#-kebutuhan-server)
3. [Instalasi](#-instalasi)
4. [Pengaturan Pertama Kali](#-pengaturan-pertama-kali-bootstrap)
5. [Menambahkan Host yang Dipantau](#-menambahkan-host-yang-dipantau)
6. [Manajemen Service](#-manajemen-service)
7. [Update Pulse](#-update-pulse)
8. [Uninstall](#-uninstall)
9. [Troubleshooting](#-troubleshooting)

---

## 🎯 Apa itu Pulse?

| Fakta | Nilai |
|---|---|
| Developer | rcourtman (Pulse Relay) |
| Lisensi | **MIT (Community, gratis)** |
| Bahasa | Go (binary tunggal!) |
| Port default | **7655** |
| Versi stable | **v6.1.2** |
| Platform | Proxmox VE/PBS/PMG, Docker/Podman, Kubernetes, TrueNAS, Linux/Win/macOS, vSphere (beta) |

**Kelebihan utama:**
- 🤖 **AI Patrol** — patroli terjadwal yang menemukan *silent failures* (backup gagal, restart loop, container tidak sehat)
- 🔍 **Multi-platform** dalam satu dashboard
- 🔐 **Aman**: kredensial terenkripsi, token API scoped
- 🪶 **Ringan**: binary Go tunggal — tanpa database eksternal, tanpa runtime

---

## 💻 Kebutuhan Server

| Requirement | Minimal |
|---|---|
| OS | **Ubuntu 24.04 LTS** (Noble) |
| RAM | 1 GB |
| Disk | 5 GB |
| Port | 7655 |
| Arsitektur | amd64 (x86_64) |

---

## 🚀 Instalasi

### Opsi 1 — Otomatis (Direkomendasikan)
```bash
# 1. Clone repo
git clone https://github.com/vanderstark/pulse-monolith.git
cd pulse-monolith

# 2. Jalankan installer
#    (download binary resmi, pasang ke /usr/local/bin, buat systemd service)
sudo bash install.sh
```

### Opsi 2 — Manual (Langkah demi Langkah)
```bash
# 1. Download binary resmi
export PULSE_VERSION=v6.1.2
curl -fsSL "https://github.com/rcourtman/Pulse/releases/download/${PULSE_VERSION}/pulse-${PULSE_VERSION}-linux-amd64.tar.gz" -o /tmp/pulse.tar.gz
tar -xzf /tmp/pulse.tar.gz -C /tmp/

# 2. Pasang ke /usr/local/bin
sudo install -m 0755 /tmp/bin/pulse /usr/local/bin/pulse

# 3. Buat direktori data
sudo mkdir -p /etc/pulse

# 4. Service systemd
sudo cp pulse.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now pulse

# 5. Cek
curl -s http://127.0.0.1:7655
```

---

## 🔐 Pengaturan Pertama Kali (Bootstrap)

Pulse aman secara default — perlu **token** untuk membuat akun admin:

### Langkah 1 — Ambil Bootstrap Token
```bash
sudo pulse bootstrap-token
```
Salin token yang muncul.

### Langkah 2 — Buka browser
1. Buka `http://IP-server:7655`
2. Tempel **Bootstrap Token**
3. Ikuti **Quick Security Setup** (buat admin user + API token)
4. Selesai — dashboard terbuka

---

## 🖥️ Menambahkan Host yang Dipantau

### Cara 1 — Proxmox VE (native)
1. Dashboard: **Settings → Infrastructure → Add Proxmox**
2. Isi URL/API token Proxmox
3. Pulse membaca VM, LXC, storage, dan **backup PBS** otomatis

### Cara 2 — Linux/macOS/Windows (unified agent)
1. **Settings → Infrastructure → Install on a host**
2. Salin perintah → jalankan di host target (agent di-download dari server Pulse)

### Cara 3 — Docker host
Pasang agent di host Docker dengan akses socket (server Pulse sendiri tidak perlu Docker).

---

## 🔧 Manajemen Service

```bash
# Status & log
systemctl status pulse
journalctl -u pulse -f

# Restart setelah update/konfigurasi
systemctl restart pulse

# Auto-start saat boot (sudah otomatis)
systemctl is-enabled pulse
```

---

## 🔄 Update Pulse

```bash
# 1. Unduh versi baru
export PULSE_VERSION=vX.Y.Z   # ganti dengan versi terbaru
curl -fsSL "https://github.com/rcourtman/Pulse/releases/download/${PULSE_VERSION}/pulse-${PULSE_VERSION}-linux-amd64.tar.gz" -o /tmp/pulse.tar.gz
tar -xzf /tmp/pulse.tar.gz -C /tmp/

# 2. Ganti binary & restart
sudo install -m 0755 /tmp/bin/pulse /usr/local/bin/pulse
sudo systemctl restart pulse

# 3. Verifikasi
curl -s http://127.0.0.1:7655
```

Cek rilis terbaru: https://github.com/rcourtman/Pulse/releases

---

## 🗑️ Uninstall

```bash
sudo bash uninstall.sh
```

Atau manual:
```bash
sudo systemctl stop pulse
sudo systemctl disable pulse
sudo rm -f /etc/systemd/system/pulse.service
sudo systemctl daemon-reload
sudo rm -f /usr/local/bin/pulse
sudo rm -rf /etc/pulse /opt/pulse
```

---

## 🛠️ Troubleshooting

| Masalah | Solusi |
|---|---|
| Service gagal start | `journalctl -u pulse -e` (cek error) |
| Arsitektur arm64/aarch64 | Download tarball arm64 dari GitHub Releases |
| Trade binary `pulse` tidak ditemukan | Cek isi tar.gz punya `bin/pulse` |
| Tidak bisa akses dari LAN | `sudo ufw allow 7655/tcp` |
| Lupa token bootstrap | `sudo pulse bootstrap-token` |
| Port 7655 dipakai | Ganti di `pulse.service` → `pulse --addr :7656` (cek docs) |

---

## 📦 Repo Lain

- **Versi Docker Compose** (container): https://github.com/vanderstark/pulse-docker
- Project asli Pulse: https://github.com/rcourtman/Pulse

---

## ⚖️ Catatan

- Pulse Community = **gratis & open source (MIT)**. Versi Pro/Relay berbayar dengan fitur tambahan.
- Dokumentasi resmi: https://github.com/rcourtman/Pulse/tree/main/docs

---
*Pulse — Monolith Ubuntu 24.04 edition, dibuat untuk kemudahan deploy*