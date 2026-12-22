# Kipas USB otomatis di STB HG680P (Armbian)

Kipas USB menyala di 60°C dan mati di 50°C, tanpa alat tambahan.
Daya USB diatur lewat GPIOAO_4 (sysfs 516 di kernel 6.12.117-ophub).

> **Peringatan:** SEMUA port USB ikut mati. Jangan colok flashdisk
> atau perangkat lain selain kipas.

## Pasang
```bash
sudo install -m 755 kipas.sh /usr/local/bin/kipas.sh
sudo install -m 644 kipas.service /etc/systemd/system/kipas.service
sudo systemctl daemon-reload
sudo systemctl enable --now kipas
journalctl -u kipas -f
```

## Memindahkan data flashdisk ke SD card
SD card dipasang di `/mnt/usb`, jadi path aplikasi tidak perlu diubah.

1. Hentikan semua service yang memakai `/mnt/usb`.
2. `sudo rsync -aHAXx --numeric-ids --exclude=/lost+found /mnt/usb/ /mnt/data/`
3. Cek dengan opsi `-n --itemize-changes`; hasilnya harus kosong.
4. Cadangkan `/etc/fstab`, nonaktifkan baris flashdisk, arahkan SD card ke `/mnt/usb`.
5. Reboot, cek `findmnt /mnt/usb`, baru cabut flashdisk.

## Hasil uji (22 Des 2026)
| Uji | Hasil | Sumber |
|---|---|---|
| GPIO 516 = 0 | Kipas mati, USB disconnect | Tes di STB, dmesg |
| Suhu idle | sekitar 41°C | thermal_zone0 |
| Beban 4 core | Kipas nyala di 60°C | journalctl -u kipas |
| Mati di 50°C | Belum diamati | - |

## Referensi
- https://github.com/lutfailham96/s905x-gpio (pin USB HG680P)
- https://github.com/ophub/amlogic-s9xxx-armbian/issues/197 (log boot GPIOAO_4)
