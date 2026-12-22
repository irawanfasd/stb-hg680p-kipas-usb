# Kipas USB otomatis di STB HG680P (Armbian)

Kontrol kipas USB tanpa alat tambahan, lewat GPIOAO_4.

- Suhu: nyala di 60°C, mati di 50°C.
- Jadwal: 15 menit pada jam 06, 09, 12, 15, dan 18 (WIB).
- Script berhenti = kipas menyala.

> **Peringatan:** SEMUA port USB ikut mati. Jangan colok flashdisk
> selama service aktif.

## Pasang
```bash
sudo install -m 755 kipas.sh /usr/local/bin/kipas.sh
sudo install -m 644 kipas.service /etc/systemd/system/kipas.service
sudo systemctl daemon-reload
sudo systemctl enable --now kipas
```

## Hasil uji (22 Des 2026)
| Uji | Hasil | Sumber |
|---|---|---|
| GPIO 516 = 0 | Kipas mati, USB disconnect | Tes di STB, dmesg |
| Beban 4 core | Kipas nyala di 60°C | journalctl -u kipas |
| Mati di 50°C | Belum diamati | - |
| Jadwal | Belum diamati | - |

## Referensi
- https://github.com/lutfailham96/s905x-gpio
- https://github.com/ophub/amlogic-s9xxx-armbian/issues/197
