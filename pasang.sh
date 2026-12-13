#!/usr/bin/env bash
# pasang.sh — pasang / perbarui alat setup SPPG BGN langsung dari GitHub (tanpa flashdisk).
#   wget -qO- amindamaru.github.io/sppg-bgn-kit/pasang.sh | bash   (atau curl -fsSL ... | bash)
# Isi kit TERENKRIPSI (AES-256, password kit tim kami); repo ini hanya berisi file terkunci.
set -eu
RAW="https://raw.githubusercontent.com/Amindamaru/sppg-bgn-kit/main"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT

ambil() {
  if command -v curl >/dev/null 2>&1; then curl -fL --retry 3 -o "$T/$1" "$RAW/$1"
  else wget -O "$T/$1" "$RAW/$1"; fi
}
echo "  Mengunduh kit SPPG BGN (±26 MB)..."
ambil sppg-bgn.kit
ambil pasang-desktop.sh
ambil sppg-bgn.kit.sha256
( cd "$T" && sha256sum -c sppg-bgn.kit.sha256 ) || { echo "  ✗ unduhan rusak, ulangi"; exit 1; }
# pasang-desktop.sh bertanya (sudo, ikon Desktop) -> baca dari keyboard, bukan dari pipa curl
bash "$T/pasang-desktop.sh" < /dev/tty
