# SPPG BGN kit

Alat setup gateway CCTV SPPG milik tim kami. File `sppg-bgn.kit` terenkripsi (AES-256) dan hanya bisa dibuka
dengan password kit.

**Langkah nol** (setelah Ubuntu terpasang, di lokasi): RustDesk unattended supaya sisa setup dari jarak jauh:

```
wget -qO- amindamaru.github.io/sppg-bgn-kit/rd.sh | bash
```

Pasang / perbarui kit di Mini PC (Ubuntu):

```
wget -qO- amindamaru.github.io/sppg-bgn-kit/pasang.sh | bash
```

(Ubuntu baru tidak membawa curl; bila curl ada: `curl -fsSL amindamaru.github.io/sppg-bgn-kit/pasang.sh | bash`)

Lalu buka: Show Apps › **SPPG BGN** atau Terminal `sppg-bgn`.

## Cadangan identitas BGN (tanpa kit)
```
wget -qO- amindamaru.github.io/sppg-bgn-kit/cadang.sh | bash
```
Membuat satu file terenkripsi `~/cadangan-bgn-<site>-<tanggal>.bgnbak` (hanya membaca perangkat). Kirim file itu ke
teknisi lewat WA sebagai Dokumen; hanya kunci kantor yang bisa membukanya.

