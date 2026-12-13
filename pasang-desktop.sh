#!/usr/bin/env bash
# pasang-desktop.sh — pasang alat setup SPPG BGN ke Mini PC. Skrip TERENKRIPSI (sppg-bgn.kit, AES-256) dengan
# password KITA (bukan password sudo). Pemilik 11 Des 2026: "script itu exclusive punya kita, hanya kita yang bisa akses".
#   - /opt/sppg-bgn/sppg-bgn.kit  = file terenkripsi (root yang tahu password sudo pun tidak bisa membaca isinya)
#   - buka: Show Apps > "SPPG BGN"  atau Terminal  sppg-bgn  -> minta PASSWORD KIT -> dibuka ke RAM (/dev/shm),
#     dihapus otomatis saat menu ditutup
#   - tidak ada folder/ikon di Desktop (kecuali dijawab y; ikon pun tetap minta password kit)
# Jalankan dari flashdisk:  bash pasang-desktop.sh   (ulang kapan saja untuk memperbarui kit)
set -eu

SRC="$(cd "$(dirname "$0")" && pwd)"
DEST="/opt/sppg-bgn"
BIN="/usr/local/bin/sppg-bgn"

echo "============================================================"
echo "  MEMASANG ALAT SETUP SPPG BGN (terkunci password kit)"
echo "============================================================"
[ -f "$SRC/sppg-bgn.kit" ] || { echo "  ✗ sppg-bgn.kit tidak ada di $SRC (bungkus dulu di PC kantor: bungkus-kit.sh)"; exit 1; }
command -v openssl >/dev/null || { echo "  ✗ openssl tidak ada (sudo apt install openssl)"; exit 1; }
echo "  Password sudo Mini PC diperlukan untuk memasang."
sudo -v

sudo mkdir -p "$DEST"
sudo cp -f "$SRC/sppg-bgn.kit" "$DEST/sppg-bgn.kit"
sudo chown -R root:root "$DEST"; sudo chmod 755 "$DEST"; sudo chmod 644 "$DEST/sppg-bgn.kit"
echo "  ✓ kit terenkripsi -> $DEST/sppg-bgn.kit"

sudo tee "$BIN" >/dev/null <<'EOF'
#!/usr/bin/env bash
# sppg-bgn — buka kit SPPG BGN dengan password kit, jalankan menu, hapus saat keluar
set -u
echo "  ALAT SETUP SPPG BGN — khusus tim kami"
read -rsp "  Password kit: " P; echo
T="$(mktemp -d /dev/shm/.sppg-XXXXXX 2>/dev/null || mktemp -d /tmp/.sppg-XXXXXX)"
chmod 700 "$T"
trap 'rm -rf "$T"' EXIT HUP INT TERM
if ! KITPW="$P" openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -pass env:KITPW -in /opt/sppg-bgn/sppg-bgn.kit 2>/dev/null \
     | tar xzf - -C "$T" 2>/dev/null || [ ! -f "$T/menu.sh" ]; then
  unset P; echo "  Password salah."; sleep 2; exit 1
fi
unset P
bash "$T/menu.sh"
EOF
sudo chmod 755 "$BIN"
echo "  ✓ perintah: sppg-bgn"

APPS="$HOME/.local/share/applications"
mkdir -p "$APPS"
cat > "$APPS/sppg-bgn.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Version=1.0
Name=SPPG BGN
Comment=Alat setup gateway CCTV SPPG (perlu password kit)
Exec=sppg-bgn
Icon=utilities-terminal
Terminal=true
Categories=Utility;
EOF
echo "  ✓ ikon 'SPPG BGN' di daftar aplikasi (Show Apps)"

# bersihkan versi lama yang terbuka (Desktop / /opt tanpa enkripsi)
[ -d "$HOME/Desktop/SPPG-BGN" ] && rm -rf "$HOME/Desktop/SPPG-BGN" && echo "  ✓ folder lama di Desktop dihapus"
[ -f "$HOME/Desktop/SPPG BGN.desktop" ] && rm -f "$HOME/Desktop/SPPG BGN.desktop" && echo "  ✓ ikon lama di Desktop dihapus"
sudo find "$DEST" -mindepth 1 ! -name sppg-bgn.kit -exec rm -rf {} + 2>/dev/null || true

read -rp "  Tampilkan ikon juga di Desktop? (tetap minta password kit) (y/n): " DSK || DSK=n
if [ "${DSK,,}" = y ]; then
  cp -f "$APPS/sppg-bgn.desktop" "$HOME/Desktop/SPPG BGN.desktop"
  chmod +x "$HOME/Desktop/SPPG BGN.desktop"
  gio set "$HOME/Desktop/SPPG BGN.desktop" metadata::trusted true 2>/dev/null || true
  echo "  ✓ ikon di Desktop"
fi

echo
echo "  Selesai. Buka lewat: Show Apps > SPPG BGN, atau Terminal: sppg-bgn  (password KIT, bukan sudo)."
echo "  Flashdisk JANGAN ditinggal di lokasi."
echo
read -rp "  Tekan Enter untuk menutup..." _ || true
