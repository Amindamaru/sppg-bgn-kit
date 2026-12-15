#!/usr/bin/env bash
# rd.sh — LANGKAH NOL setelah Ubuntu terpasang: RustDesk unattended supaya sisa setup bisa dari jarak jauh.
#   wget -qO- amindamaru.github.io/sppg-bgn-kit/rd.sh | bash
#   (lewat SSH tanpa mengetik password permanen: RD_TANPA_PW=1 — password diset kemudian di layar)
# Memasang: RustDesk (autostart) + Xorg/auto-login + direct IP + password permanen + hanya-password (tanpa Accept) + tanpa monitor (headless),
# openssh-server (untuk SSH lewat TCP Tunneling RustDesk). Tidak berisi rahasia; password diketik di layar.
set -u
ok(){ printf '  \033[32m✓\033[0m %s\n' "$*"; }
no(){ printf '  \033[31m✗\033[0m %s\n' "$*"; }
VER=1.5.5
utama() {

echo "== RustDesk unattended (langkah nol)"
sudo -v || { no "sudo gagal"; exit 1; }

# mirror Indonesia sering tak terjangkau dari jaringan dapur (13 Des 2026) -> server pusat
if ! timeout 8 bash -c 'exec 3<>/dev/tcp/id.archive.ubuntu.com/80' 2>/dev/null; then
  sudo sed -i 's|http://id.archive.ubuntu.com|http://archive.ubuntu.com|g' /etc/apt/sources.list.d/ubuntu.sources /etc/apt/sources.list 2>/dev/null
  ok "mirror apt diganti ke archive.ubuntu.com"
fi
sudo apt-get update -o Acquire::Retries=2 >/dev/null 2>&1

if ! command -v rustdesk >/dev/null 2>&1; then
  DEB=/tmp/rustdesk-$VER-x86_64.deb
  wget -q --show-progress -O "$DEB" "https://github.com/rustdesk/rustdesk/releases/download/$VER/rustdesk-$VER-x86_64.deb" \
    || { no "unduh RustDesk gagal (internet?)"; exit 1; }
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y "$DEB" >/dev/null && ok "RustDesk $VER terpasang" || { no "pasang RustDesk gagal"; exit 1; }
else
  ok "RustDesk sudah ada"
fi
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y openssh-server >/dev/null 2>&1 && ok "openssh-server" || no "openssh-server gagal (tidak wajib)"
sudo systemctl enable --now rustdesk.service >/dev/null 2>&1 && ok "RustDesk jalan otomatis saat boot"

if [ "${RD_TANPA_PW:-}" = 1 ]; then
  # dipasang teknisi lewat SSH (13 Des 2026): password permanen diketik pemilik sendiri di layar, bukan lewat SSH
  no "password permanen BELUM diset — di layar Mini PC: Terminal  sudo rustdesk --password '<password>'  atau kit menu 4.3"
else
while true; do
  read -rsp "  Password PERMANEN RustDesk (min. 8, dari Sinar Lestari): " P1; echo
  read -rsp "  Ulangi                                              : " P2; echo
  [ "$P1" = "$P2" ] && [ ${#P1} -ge 8 ] && break
  no "tidak sama / kurang dari 8 karakter"
done
sudo rustdesk --password "$P1" 2>/dev/null </dev/null | grep -q 'Done!' && ok "password permanen diset" || no "gagal set password (Settings > Security)"
unset P1 P2
fi
G=0
for kv in "approve-mode password" "verification-method use-permanent-password" "allow-linux-headless Y"; do
  sudo rustdesk --option $kv >/dev/null 2>&1 || G=1
done
[ $G = 0 ] && ok "hanya password permanen (tanpa Accept), boleh tanpa monitor" \
  || no "opsi gagal — manual: Settings > Security > Approve mode = Password, Use permanent password"
sudo rustdesk --option direct-server Y >/dev/null 2>&1 && ok "direct IP access (LAN, port 21118)"
# Wayland = RustDesk minta orang di layar memilih layar (13 Des 2026, unit HL9IAHQE) -> Xorg + auto-login
GDM=/etc/gdm3/custom.conf
if [ -f "$GDM" ]; then
  sudo cp -n "$GDM" "$GDM.asli" 2>/dev/null
  sudo python3 - "$GDM" "$USER" <<'PY'
import sys, configparser
p, u = sys.argv[1], sys.argv[2]
c = configparser.ConfigParser(strict=False, interpolation=None); c.optionxform = str
c.read(p)
if not c.has_section("daemon"): c.add_section("daemon")
c.set("daemon", "WaylandEnable", "false")
c.set("daemon", "AutomaticLoginEnable", "true")
c.set("daemon", "AutomaticLogin", u)
with open(p, "w") as f: c.write(f)
PY
  ok "sesi Xorg + auto-login '$USER' (berlaku setelah RESTART)"
  RESTART=1
fi
sudo systemctl restart rustdesk.service >/dev/null 2>&1
sleep 3
ID="$(sudo rustdesk --get-id 2>/dev/null | tail -1)"
echo
printf '  \033[1mID RustDesk: %s\033[0m\n' "${ID:-buka aplikasi RustDesk untuk melihat ID}"
echo "  Kirim ID ini ke Sinar Lestari (WA). Password JANGAN dikirim lewat chat."
[ "${RESTART:-0}" = 1 ] && echo "  RESTART Mini PC sekali (sudo reboot) supaya remote tidak tertahan pesan Wayland."
}
utama </dev/tty
