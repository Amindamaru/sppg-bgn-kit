# SPPG BGN kit

Alat setup gateway CCTV SPPG milik tim kami. File `sppg-bgn.kit` terenkripsi (AES-256) dan hanya bisa dibuka
dengan password kit.

Pasang / perbarui di Mini PC (Ubuntu):

```
wget -qO- amindamaru.github.io/sppg-bgn-kit/pasang.sh | bash
```

(Ubuntu baru tidak membawa curl; bila curl ada: `curl -fsSL amindamaru.github.io/sppg-bgn-kit/pasang.sh | bash`)

Lalu buka: Show Apps › **SPPG BGN** atau Terminal `sppg-bgn`.
