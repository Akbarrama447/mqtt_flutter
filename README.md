# MQTT IoT Control App

Aplikasi Flutter untuk mengontrol dan memonitor perangkat IoT melalui protokol MQTT.

## Fitur Utama

- Login ke MQTT broker dengan credentials
- Koneksi ke broker.emqx.io
- Subscribe ke topic sensor suhu dan kelembapan
- Publish command ke topic kontrol LED
- Dashboard real-time untuk data sensor
- Histori data sensor dengan database lokal
- Rekomendasi otomatis berdasarkan data sensor
- Auto-reconnect ke MQTT broker

## Konfigurasi MQTT

- **Server**: broker.emqx.io
- **Port**: 1883 (non-secure, udah dipasangin di aplikasi)
- **Username**: emqx
- **Password**: public
- **Topics**:
  - Subscribe: `polines/33424202/data/sensor/suhu` (suhu)
  - Subscribe: `polines/33424202/data/sensor/humidity` (kelembapan)
  - Publish: `polines/33424202/data/led` (kontrol LED)

## Cara Install

1. Pastikan kamu punya Android device
2. Download file APK dari folder `build/app/outputs/flutter-apk/app-debug.apk`
3. Install APK di Android device kamu
4. Pastikan Android device kamu terkoneksi ke internet

## Cara Menggunakan

1. Buka aplikasi
2. Klik tombol "Connect to MQTT" (kredensial default sudah diisi)
3. Tunggu koneksi berhasil (indikator berubah hijau)
4. Monitor data suhu dan kelembapan akan muncul di dashboard
5. Gunakan toggle untuk mengontrol LED
6. Lihat histori data di menu History (ikon jam)

## Catatan

- Aplikasi ini dirancang optimal untuk Android (konek ke port 1883 via TCP)
- Di web browser, aplikasi akan coba konek via WebSocket (wss://) ke port 443
- Beberapa plugin (seperti database lokal) gak support di web
- Fitur full tersedia di Android, sebagian fitur mungkin terbatas di web

## Troubleshooting

Jika koneksi gagal di Android:
- Pastikan device kamu terkoneksi ke internet
- Pastikan MQTT broker masih aktif
- Periksa kembali konfigurasi topic di ESP32

Jika error di web browser:
- Error plugin adalah normal karena keterbatasan web
- Coba di Android device untuk pengalaman full
- Pastikan kamu pake broker yang support WebSocket (port 443/80)