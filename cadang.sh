#!/usr/bin/env bash
# cadang.sh — cadangkan identitas BGN Mini PC/laptop ini jadi SATU file terenkripsi (CV Helios / Akatsuki).
#   wget -qO- amindamaru.github.io/sppg-bgn-kit/cadang.sh | bash
# Hasil: ~/cadangan-bgn-<site>-<tanggal>.bgnbak  -> kirim file itu ke teknisi lewat WA.
# File terkunci kunci publik di bawah: hanya pemegang kunci privat (kantor) yang bisa membukanya; aman dikirim.
# Tidak mengubah apa pun di perangkat ini (hanya membaca).
utama() {
set -u
ok(){ printf '  \033[32m✓\033[0m %s\n' "$*"; }; no(){ printf '  \033[31m✗\033[0m %s\n' "$*"; }
gagal(){ no "$*"; exit 1; }
echo "== Cadangan identitas BGN (terenkripsi)"
sudo -v || gagal "sudo gagal (masukkan password login perangkat ini)"
sudo test -f /var/lib/tailscale/tailscaled.state || gagal "VPN BGN belum terpasang di perangkat ini"
SITE="$(sudo grep -s '^SPPG_ID=' /etc/onvif-agent/credentials.env | cut -d= -f2 | tr -d '"[:space:]' | tr 'A-Z' 'a-z')"
[ -n "$SITE" ] || SITE="$(hostname | sed 's/^sppg-//' | tr 'A-Z' 'a-z')"
T="$(mktemp -d)"; trap 'sudo rm -rf "$T"' EXIT; D="$T/isi"; mkdir -p "$D"
sudo tar czf "$D/tailscale-lib.tgz" -C /var/lib tailscale || gagal "gagal membaca identitas VPN"
if sudo test -d /etc/onvif-agent; then
  sudo tar czf "$D/onvif-agent-full.tgz" -C / --exclude=var/lib/onvif-agent/cache --exclude=var/lib/onvif-agent/sent \
    --exclude=var/lib/onvif-agent/failed --exclude=var/lib/onvif-agent/quarantine etc/onvif-agent var/lib/onvif-agent \
    $( [ -f /etc/systemd/system/onvif-agent.service ] && echo etc/systemd/system/onvif-agent.service ) || gagal "gagal membaca agen BGN"
fi
sudo cp /usr/local/share/ca-certificates/headscale-derp.crt "$D/" 2>/dev/null || true
grep 'argus-core-sipgn.bgn.go.id' /etc/hosts > "$D/hosts-argus.txt" 2>/dev/null || true
{ echo "Site ID : $SITE"; echo "Host    : $(hostname)"; echo "VPN IP  : $(tailscale ip -4 2>/dev/null | head -1)"; echo "Dibuat  : $(date '+%Y-%m-%d %H:%M')"; echo "Sumber  : cadang.sh"; } > "$D/INFO.txt"
sudo chown -R "$(id -u):$(id -g)" "$D"
cat > "$T/pub.pem" <<'KUNCI'
-----BEGIN PUBLIC KEY-----
MIICIjANBgkqhkiG9w0BAQEFAAOCAg8AMIICCgKCAgEAuhhGgXpssUS3fn8EXIfM
Yijo74IkS9Mmck4SRsz8hLH0lozpZbnSP1wts5erejpqXMid2kwGdy9KjGohT9xM
GwQ7z9Xtqpe0WXxoM5x48ChrkmiTCZYQM8KWfgyhHV4zqm2XoSoOK6/jocjBzKtX
VHyyMFy4LgNxThuNHcxa53WuK9Od0XBoQ+A1xZVzyWsWZi8z/LJAJRWaqyp5AUWi
hprO1sIAicDCIor2fkePB+SFZ99ONYe5wpfnOkd0HSjPqpBvGDRmot7yvjd4lLby
ZR6aDMAJ0Az51PmQGZKVj9OyjK+ZYYMZWV7nm2qeJbQmqtc5D//tFDeEtqdDyQJu
GW0oPRlB4abykHSQqPr2v+thlkIZkJOtYiD1LEMXUCR7049hgx3PsbgaUyQYGNR6
DrbDgPcovVq3WAdrI6JfnGY+nz+g6ciau7y1Z/lHp60roLCH5CJPYR/t99ulMF8p
kLoXtV8XxaP5/wJ9h4ycTlrDQAPI5gtQW3A0vAcUOlzVb6daE+u5OlEuyAf7V1/q
dEDBX6u3iJJ5uoJEpvxjtazgnSJCTtzOOjkewoB/0g2zHxsOvOZe8mlLz7WjgQWe
z+l6X9+YvpIloVSiAUEyUmOnwrWkxcmF2VmeynPrrYAO/Qtr6wi5+XfQxVcdRmG9
FB+pRQhhyFVCLCELq0lKuOkCAwEAAQ==
-----END PUBLIC KEY-----
KUNCI
set -o pipefail
openssl rand -hex 32 > "$T/kunci.bin" && [ -s "$T/kunci.bin" ] || gagal "kunci acak gagal"
tar czf - -C "$D" . | openssl enc -aes-256-cbc -pbkdf2 -iter 200000 -pass file:"$T/kunci.bin" -out "$T/data.enc" && [ -s "$T/data.enc" ] || gagal "enkripsi gagal"
openssl pkeyutl -encrypt -pubin -inkey "$T/pub.pem" -pkeyopt rsa_padding_mode:oaep -in "$T/kunci.bin" -out "$T/kunci.enc" && [ -s "$T/kunci.enc" ] || gagal "penguncian gagal"
openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -pass file:"$T/kunci.bin" -in "$T/data.enc" | tar tzf - > "$T/daftar.txt" \
  && grep -q tailscale-lib.tgz "$T/daftar.txt" || gagal "uji buka gagal"
OUT="$HOME/cadangan-bgn-$SITE-$(date +%Y%m%d-%H%M).bgnbak"
tar cf "$OUT" -C "$T" kunci.enc data.enc || gagal "gagal menulis file"
echo
ok "file cadangan: $OUT ($(du -h "$OUT" | cut -f1))"
echo "  Kirim file ini ke teknisi lewat WA (sebagai Dokumen). Isinya terenkripsi; aman dikirim."
echo "  Setelah teknisi konfirmasi diterima, file boleh dihapus dari perangkat ini."
}
utama
