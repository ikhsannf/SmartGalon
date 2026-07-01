# PRD — Sistem Monitoring Galon Air Pintar (Smart Galon Monitor)
## Integrasi IoT ESP32 + Firebase + Aplikasi Mobile Flutter

---

## 1. DOCUMENT CONTROL & METADATA

| Atribut           | Detail                                              |
|-------------------|-----------------------------------------------------|
| **Judul Dokumen** | Product Requirement Document (PRD) — Smart Galon Monitor |
| **Versi**         | v1.0.0                                              |
| **Status**        | Draft — Awaiting Review                             |
| **Tanggal Dibuat**| 28 Juni 2026                                        |
| **Terakhir Diperbarui** | 28 Juni 2026                                  |
| **Penulis**       | Tim Pengembang Proyek IoT                           |
| **Reviewer**      | —                                                   |
| **Target Rilis**  | Q3 2026                                             |

### Tim Pengembang

| Peran                    | Tanggung Jawab                                              |
|--------------------------|-------------------------------------------------------------|
| Hardware Engineer        | Pemrograman ESP32, kalibrasi sensor HX711, integrasi Firebase |
| Mobile Developer         | Pengembangan aplikasi Flutter, integrasi FCM & Firebase     |
| Backend/Database Engineer| Perancangan schema Firebase, Security Rules, FCM server     |
| QA/Tester                | Pengujian fungsional, UAT, stress test koneksi              |

---

## 2. EXECUTIVE SUMMARY & PROBLEM STATEMENT

### 2.1 Latar Belakang

Air minum dalam kemasan galon merupakan kebutuhan primer di lingkungan perkantoran, sekolah, dan institusi pendidikan. Kehabisan air galon seringkali terjadi tanpa disadari — terutama di saat jam sibuk — sehingga menimbulkan ketidaknyamanan yang berulang dan menghambat produktivitas pengguna.

**Kondisi eksisting saat ini:**
- Alat IoT berbasis **ESP32** telah berhasil mengukur sisa air galon menggunakan **2 buah Load Cell dengan driver HX711**.
- Alat sudah dilengkapi **buzzer** dan **LED fisik** sebagai indikator lokal (berbunyi/menyala ketika air habis).
- Data berat dikirimkan secara berkala ke **Google Sheets** untuk logging dan ke **Telegram Bot** sebagai notifikasi teks.

### 2.2 Permasalahan yang Diidentifikasi

| # | Masalah                                  | Dampak                                                    |
|---|------------------------------------------|-----------------------------------------------------------|
| 1 | Tidak ada pemantauan visual real-time    | Pengguna tidak tahu sisa air tanpa melihat fisik galon    |
| 2 | Alarm lokal (buzzer) mengganggu          | Suara buzzer terus berbunyi meski sudah diketahui         |
| 3 | Notifikasi Telegram bersifat pasif       | Mudah terlewat, tidak ada alarm darurat di ponsel         |
| 4 | Tidak ada kontrol jarak jauh             | Mematikan buzzer mengharuskan interaksi fisik ke alat     |
| 5 | Tidak ada kalibrasi jarak jauh (tare)    | Reset sensor memerlukan akses fisik ke perangkat          |
| 6 | Threshold air tidak dapat dikonfigurasi  | Batas "hampir habis" bersifat statis di firmware          |

### 2.3 Solusi yang Ditawarkan

Proyek ini mengembangkan ekosistem monitoring terintegrasi dengan tiga komponen:

1. **ESP32 (Hardware)** — Meningkatkan firmware untuk berkomunikasi dengan Firebase Realtime Database secara dua arah: mengirim data berat dan membaca perintah kontrol dari aplikasi.
2. **Firebase Realtime Database** — Menjadi jembatan data antara hardware dan aplikasi mobile dengan latensi rendah (< 1 detik).
3. **Aplikasi Mobile Flutter** — Antarmuka pengguna yang menampilkan data berat secara real-time, memungkinkan kontrol jarak jauh (mute alarm, tare, atur threshold), dan membunyikan alarm keras di ponsel ketika air mencapai kondisi kritis.

---

## 3. USER PERSONAS & KEY USE CASES

### 3.1 User Personas

---

**Persona 1 — Staf Administrasi / Office Boy**

> *"Saya ingin tahu kalau air galon mau habis sebelum tamu datang."*

- **Nama Representatif:** Pak Budi
- **Peran:** Penjaga kebersihan/logistik di kantor atau sekolah
- **Perangkat:** Smartphone Android kelas menengah
- **Kebutuhan Utama:** Notifikasi dini agar dapat menyiapkan galon pengganti tepat waktu
- **Pain Point:** Tidak sempat memantau galon karena sibuk dengan tugas lain

---

**Persona 2 — Kepala Ruangan / Supervisor**

> *"Saya perlu tahu kondisi air di ruangan tanpa harus keluar dari ruang kerja saya."*

- **Nama Representatif:** Bu Dewi
- **Peran:** Kepala tata usaha / manajer operasional
- **Perangkat:** Smartphone iOS atau Android flagship
- **Kebutuhan Utama:** Dashboard pemantauan real-time yang bersih dan informatif
- **Pain Point:** Bunyi buzzer mengganggu rapat, ingin mematikannya dari jarak jauh

---

**Persona 3 — Teknisi / Developer (Admin Sistem)**

> *"Saya perlu mengkalibrasi sensor tanpa harus datang langsung ke lokasi alat."*

- **Nama Representatif:** Ikhsan (Developer)
- **Peran:** Pengelola teknis alat IoT
- **Perangkat:** Smartphone flagship + akses ke firmware ESP32
- **Kebutuhan Utama:** Fitur tare jarak jauh, pengaturan threshold dinamis
- **Pain Point:** Sensor perlu dikalibrasi ulang setelah galon diganti

---

### 3.2 Key Use Cases

| ID    | Use Case                          | Aktor        | Deskripsi                                                                                      |
|-------|-----------------------------------|--------------|-----------------------------------------------------------------------------------------------|
| UC-01 | Memantau sisa air secara real-time| Semua User   | Membuka aplikasi dan melihat persentase serta berat sisa air yang diperbarui secara live       |
| UC-02 | Menerima alarm darurat di ponsel  | Semua User   | Ponsel berbunyi keras dengan suara alarm ketika air mencapai kondisi kritis (≤ threshold)     |
| UC-03 | Mematikan buzzer lokal dari jauh  | Staf / Admin | Menekan tombol "Mute" di aplikasi untuk menghentikan bunyi buzzer/LED di lokasi alat          |
| UC-04 | Kalibrasi sensor (Remote Tare)    | Admin/Teknisi| Menekan tombol "Tare" di aplikasi untuk mereset titik nol sensor setelah galon baru dipasang  |
| UC-05 | Mengatur batas ambang air         | Admin/Teknisi| Memasukkan nilai threshold baru (kg) yang menentukan kapan alarm kritis dipicu                |
| UC-06 | Menerima push notification        | Semua User   | Menerima notifikasi FCM berprioritas tinggi meski aplikasi tertutup atau layar terkunci        |
| UC-07 | Menonaktifkan alarm di ponsel     | Semua User   | Menghentikan alarm ponsel yang sedang berbunyi dengan menekan tombol "Stop Alarm" di aplikasi |

---

## 4. SYSTEM ARCHITECTURE & DATA FLOW

### 4.1 Gambaran Arsitektur Sistem

```
┌─────────────────────────────────────────────────────────────────────┐
│                         HARDWARE LAYER                              │
│                                                                     │
│   [Load Cell x2]──[HX711]──[ESP32]──[Buzzer + LED]                 │
│                              │                                      │
│                         WiFi (HTTPS/WSS)                            │
└──────────────────────────────┼──────────────────────────────────────┘
                               │
┌──────────────────────────────▼──────────────────────────────────────┐
│                        BACKEND LAYER                                │
│                                                                     │
│   ┌──────────────────────┐    ┌──────────────────────────────────┐  │
│   │  Firebase Realtime   │    │   Firebase Cloud Messaging (FCM) │  │
│   │  Database (RTDB)     │◄──►│   (Push Notification Server)     │  │
│   └──────────────────────┘    └──────────────────────────────────┘  │
│              ▲                              │                        │
└──────────────┼──────────────────────────────┼──────────────────────┘
               │                              │
┌──────────────┼──────────────────────────────▼──────────────────────┐
│                       MOBILE LAYER (Flutter)                        │
│                                                                     │
│   ┌──────────────────────────────────────────────────────────────┐  │
│   │  Flutter App                                                 │  │
│   │  ├── Dashboard (Real-time listener Firebase RTDB)            │  │
│   │  ├── Control Panel (Write ke Firebase RTDB)                  │  │
│   │  ├── Local Alarm (just_audio / flutter_ringtone)             │  │
│   │  └── Push Notification Handler (firebase_messaging / FCM)    │  │
│   └──────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────┘
```

### 4.2 Alur Data (Data Flow)

#### Alur A — Pemantauan Berat Real-Time

```
Load Cell x2
    │ (sinyal analog)
    ▼
Driver HX711
    │ (data digital via pin DOUT/SCK)
    ▼
ESP32 (hitung berat & persentase)
    │ (tulis ke Firebase RTDB: /galon/berat_kg, /galon/persentase)
    ▼
Firebase Realtime Database
    │ (listener aktif — event "onValue")
    ▼
Flutter App (update UI secara real-time)
```

#### Alur B — Pengiriman Perintah Kontrol (Remote Control)

```
Flutter App (user tekan tombol)
    │ (tulis ke Firebase RTDB: /control/mute, /control/tare_trigger, /control/threshold_kg)
    ▼
Firebase Realtime Database
    │ (ESP32 listener aktif — event Firebase stream)
    ▼
ESP32 (baca perubahan, eksekusi perintah)
    │ (matikan buzzer / reset sensor / simpan threshold baru)
    ▼
[Feedback] ESP32 tulis status konfirmasi ke Firebase
    │
    ▼
Flutter App (tampilkan konfirmasi perintah berhasil)
```

#### Alur C — Trigger Alarm Darurat

```
ESP32 deteksi berat ≤ threshold
    │
    ├──(1) Aktifkan buzzer + LED lokal
    │
    └──(2) Tulis ke Firebase RTDB: /galon/status = "CRITICAL"
                │
                ▼
           Firebase RTDB
                │
         ┌──────┴──────┐
         ▼             ▼
   Flutter App     FCM Trigger
   (alarm lokal)   (push notif)
         │             │
   Putar suara    Kirim notif ke
   alarm keras    semua device
   (looping)      terdaftar
```

---

## 5. FUNCTIONAL REQUIREMENTS

### 5A. ESP32 — Hardware Requirements

---

#### 5A.1 Pembacaan Sensor HX711

| ID     | Requirement                                                                                     | Prioritas |
|--------|-------------------------------------------------------------------------------------------------|-----------|
| HW-01  | ESP32 membaca nilai raw ADC dari 2 buah Load Cell melalui driver HX711 secara paralel atau seri | HIGH      |
| HW-02  | Nilai raw HX711 dikonversi menjadi nilai berat dalam satuan kilogram (kg) menggunakan faktor kalibrasi yang tersimpan di EEPROM/Preferences ESP32 | HIGH |
| HW-03  | Persentase sisa air dihitung dengan rumus: `persentase = (berat_saat_ini / berat_penuh) × 100` | HIGH      |
| HW-04  | Data berat dan persentase dikirim ke Firebase RTDB setiap **2 detik** selama kondisi normal, dan setiap **500ms** saat kondisi kritis | HIGH |
| HW-05  | Nilai berat menggunakan moving average dari 10 sampel terakhir untuk meredam noise sensor       | MEDIUM    |

**Library Arduino yang Direkomendasikan:**
- **`HX711` by bogde** (`#include "HX711.h"`) — Library standar untuk driver HX711, mendukung tare, kalibrasi, dan pembacaan rata-rata.

```cpp
// Contoh inisialisasi
#include "HX711.h"
HX711 scale1, scale2;
scale1.begin(DOUT_PIN_1, SCK_PIN_1);
scale2.begin(DOUT_PIN_2, SCK_PIN_2);
scale1.set_scale(CALIBRATION_FACTOR_1);
```

---

#### 5A.2 Logika Alarm Buzzer & LED Lokal

| ID     | Requirement                                                                     | Kondisi Trigger         | Prioritas |
|--------|---------------------------------------------------------------------------------|-------------------------|-----------|
| HW-06  | LED **Hijau** menyala solid, buzzer mati                                        | Status: **NORMAL** (> 30%) | HIGH   |
| HW-07  | LED **Kuning** berkedip lambat (1 Hz), buzzer berbunyi 1x pendek setiap 30 detik | Status: **WARNING** (10%–30%) | HIGH |
| HW-08  | LED **Merah** berkedip cepat (4 Hz), buzzer berbunyi terus-menerus (continuous beep) | Status: **CRITICAL** (≤ 10%) | HIGH |
| HW-09  | Jika perintah `mute = true` diterima dari Firebase, buzzer dan LED dinonaktifkan terlepas dari kondisi berat | Kapan saja | HIGH |
| HW-10  | Jika `mute = true` dan berat semakin berkurang hingga 0%, buzzer tetap dinonaktifkan sampai user un-mute | —         | MEDIUM    |

**Library Arduino yang Direkomendasikan:**
- Kontrol LED dan buzzer menggunakan `digitalWrite()` dan `tone()` bawaan Arduino SDK.
- Untuk manajemen timing non-blocking: **`Ticker`** (bawaan ESP32 Arduino Core) atau pola `millis()`-based.

---

#### 5A.3 Integrasi Firebase — Koneksi & Listener

| ID     | Requirement                                                                                    | Prioritas |
|--------|------------------------------------------------------------------------------------------------|-----------|
| HW-11  | ESP32 terhubung ke jaringan WiFi menggunakan `WiFi.h` dengan mekanisme auto-reconnect jika koneksi terputus | HIGH |
| HW-12  | ESP32 menggunakan Firebase Client untuk **menulis** data sensor ke path `/galon/` di Firebase RTDB | HIGH |
| HW-13  | ESP32 menggunakan Firebase Client untuk **membaca/mendengarkan** perubahan di path `/control/` secara streaming | HIGH |
| HW-14  | Jika koneksi WiFi/Firebase terputus, ESP32 tetap menjalankan logika lokal (alarm, LED) dan mencoba reconnect setiap 10 detik | HIGH |
| HW-15  | Status koneksi WiFi dan Firebase ditulis ke `/system/wifi_status` dan `/system/last_seen` di Firebase | MEDIUM |

**Library Arduino yang Direkomendasikan:**
- **`Firebase ESP32 Client` by mobizt** (`FirebaseESP32.h` atau `Firebase_Arduino_WiFi.h`) — Library komprehensif untuk RTDB, mendukung stream listener, CRUD, dan autentikasi.
- Alternatif modern: **`Firebase-ESP-Client`** (versi terbaru dari mobizt, mendukung ESP32 & ESP8266 dengan API yang lebih clean).

```cpp
// Contoh stream listener
void streamCallback(FirebaseStream data) {
  if (data.dataPath() == "/control/mute") {
    isMuted = data.boolData();
  }
  if (data.dataPath() == "/control/tare_trigger") {
    if (data.boolData()) executeTare();
  }
}
Firebase.beginStream(fbdo, "/control");
Firebase.setStreamCallback(fbdo, streamCallback, streamTimeoutCallback);
```

---

#### 5A.4 Remote Tare (Kalibrasi Nol Jarak Jauh)

| ID     | Requirement                                                                                    | Prioritas |
|--------|------------------------------------------------------------------------------------------------|-----------|
| HW-16  | Saat ESP32 mendeteksi `/control/tare_trigger = true`, ESP32 menjalankan fungsi `scale.tare()` pada kedua HX711 | HIGH |
| HW-17  | Setelah tare selesai, ESP32 menulis `/control/tare_trigger = false` dan `/galon/last_tare_time` dengan timestamp | HIGH |
| HW-18  | Nilai `berat_penuh` (berat galon baru penuh) diperbarui sesuai dengan berat yang terbaca pasca-tare + berat galon air penuh yang dikonfigurasi | MEDIUM |

---

### 5B. Flutter Mobile Application — App Requirements

---

#### 5B.1 Dashboard Utama (Real-Time Monitoring)

| ID     | Requirement                                                                                     | Prioritas |
|--------|-------------------------------------------------------------------------------------------------|-----------|
| APP-01 | Menampilkan nilai **berat sisa air** dalam satuan kg dengan 1 desimal (contoh: `8.3 kg`)        | HIGH      |
| APP-02 | Menampilkan **persentase sisa air** dengan animasi circular progress bar / gauge                | HIGH      |
| APP-03 | Menampilkan **status kondisi** secara visual dengan warna berbeda: Hijau (NORMAL), Kuning (WARNING), Merah (CRITICAL) | HIGH |
| APP-04 | Data diperbarui secara **real-time** menggunakan Firebase RTDB `onValue` stream listener tanpa perlu refresh manual | HIGH |
| APP-05 | Menampilkan informasi **waktu pembaruan terakhir** (timestamp dari data sensor)                 | MEDIUM    |
| APP-06 | Menampilkan status koneksi alat IoT (Online/Offline) berdasarkan nilai `/system/last_seen`     | MEDIUM    |
| APP-07 | Aplikasi mendukung mode **Dark Mode** dan **Light Mode** mengikuti preferensi sistem            | LOW       |

**Package Flutter yang Direkomendasikan:**
- **`firebase_database: ^11.x`** — Firebase RTDB stream listener real-time.
- **`fl_chart: ^0.69.x`** — Circular chart / gauge animasi persentase air.
- **`percent_indicator: ^4.x`** — Circular dan linear progress indicator dengan animasi.
- **`intl: ^0.19.x`** — Format timestamp (tanggal & jam) sesuai locale Indonesia.

---

#### 5B.2 Kontrol Panel (Remote Control)

| ID     | Requirement                                                                                     | Prioritas |
|--------|-------------------------------------------------------------------------------------------------|-----------|
| APP-08 | Tombol **"Mute Alarm Lokal"** — menulis `{mute: true}` ke `/control/mute` di Firebase; tombol berubah menjadi "Unmute" dengan toggle visual | HIGH |
| APP-09 | Tombol **"Unmute Alarm Lokal"** — menulis `{mute: false}` ke `/control/mute`                   | HIGH      |
| APP-10 | Tombol **"Tare (Kalibrasi Ulang)"** — menulis `{tare_trigger: true}` ke `/control/tare_trigger`, disertai konfirmasi dialog sebelum eksekusi | HIGH |
| APP-11 | Setelah tare trigger dikirim, tombol masuk ke status **loading** hingga ESP32 mengonfirmasi selesai (`tare_trigger` kembali ke `false`) | MEDIUM |
| APP-12 | Input field **"Atur Threshold Air (kg)"** — pengguna memasukkan nilai berat minimum sebelum alarm kritis dipicu, disimpan ke `/control/threshold_kg` | HIGH |
| APP-13 | Validasi input threshold: nilai harus berupa angka positif dan tidak melebihi berat galon penuh | HIGH      |
| APP-14 | Semua aksi kontrol menampilkan **SnackBar konfirmasi** (berhasil/gagal) kepada pengguna         | MEDIUM    |

**Package Flutter yang Direkomendasikan:**
- **`firebase_database: ^11.x`** — Untuk operasi write ke RTDB.
- **`flutter_riverpod: ^2.x`** atau **`provider: ^6.x`** — State management untuk status tombol (loading, muted, dll.).
- **`awesome_dialog: ^3.x`** atau dialog bawaan Flutter — Konfirmasi sebelum tare.

---

#### 5B.3 Fitur Alarm Ponsel (Local Mobile Alarm)

**5B.3a — Alarm Audio Lokal (Saat Aplikasi Terbuka / Foreground)**

| ID     | Requirement                                                                                     | Prioritas |
|--------|-------------------------------------------------------------------------------------------------|-----------|
| APP-15 | Ketika Firebase RTDB mengirim status `CRITICAL`, aplikasi **memutar suara alarm** secara looping menggunakan audio player | HIGH |
| APP-16 | Suara alarm yang diputar adalah file audio lokal (bundled dalam assets Flutter, format `.mp3` atau `.aac`) | HIGH |
| APP-17 | Volume alarm diatur ke maksimum secara programatik saat alarm dipicu                            | MEDIUM    |
| APP-18 | Alarm berhenti ketika: (a) user menekan tombol "Stop Alarm" di aplikasi, atau (b) status berubah kembali ke NORMAL/WARNING | HIGH |
| APP-19 | Tombol "Stop Alarm" menghentikan audio lokal DAN secara opsional mengirim perintah mute ke Firebase | HIGH |

**Package Flutter yang Direkomendasikan:**
- **`just_audio: ^0.9.x`** — Audio player dengan dukungan loop, kontrol volume, dan background audio.
- **`audioplayers: ^6.x`** — Alternatif yang lebih ringan untuk playback file lokal.

```dart
// Contoh implementasi dengan just_audio
final player = AudioPlayer();
await player.setAsset('assets/alarm.mp3');
await player.setLoopMode(LoopMode.one);
await player.setVolume(1.0);
await player.play();
```

**5B.3b — Push Notification (Saat Aplikasi Tertutup / Background / Layar Terkunci)**

| ID     | Requirement                                                                                     | Prioritas |
|--------|-------------------------------------------------------------------------------------------------|-----------|
| APP-20 | Aplikasi terintegrasi dengan **Firebase Cloud Messaging (FCM)** untuk menerima push notification | HIGH |
| APP-21 | Notifikasi dikirim dengan prioritas **HIGH** (`priority: "high"`) agar membangunkan ponsel dari mode doze/idle | HIGH |
| APP-22 | Payload notifikasi memuat: judul "⚠️ Air Galon Habis!", body "Sisa air: X kg (Y%). Segera ganti galon!", dan data tambahan untuk routing ke screen yang tepat | HIGH |
| APP-23 | Notifikasi yang diterima saat aplikasi **tertutup** akan membuka halaman dashboard saat di-tap | MEDIUM    |
| APP-24 | Token FCM perangkat disimpan ke Firebase RTDB di path `/devices/{device_id}/fcm_token` saat pertama kali login/install | HIGH |
| APP-25 | Trigger notifikasi FCM diinisiasi oleh **Firebase Cloud Functions** atau **ESP32 langsung via HTTP** ketika status berubah ke CRITICAL | HIGH |

**Package Flutter yang Direkomendasikan:**
- **`firebase_messaging: ^15.x`** — Integrasi FCM resmi dari Firebase.
- **`flutter_local_notifications: ^18.x`** — Untuk menampilkan notifikasi lokal dengan suara kustom dan heads-up notification.
- **`flutter_background_service: ^5.x`** — Background service agar alarm audio dapat berbunyi meski aplikasi di-minimize.

> **Catatan Implementasi FCM:** Untuk notifikasi yang dapat membunyikan alarm ringtone kustom saat layar terkunci, gunakan kombinasi:
> - `flutter_local_notifications` dengan channel Android `importance: Importance.max` dan `priority: Priority.high`.
> - Definisikan `notificationChannelId` dengan `enableVibration: true` dan `sound: RawResourceAndroidNotificationSound('alarm')`.

---

### 5C. Firebase Database Schema

Berikut adalah struktur lengkap Firebase Realtime Database yang diusulkan dalam format JSON:

```json
{
  "galon": {
    "berat_kg": 8.3,
    "persentase": 65.4,
    "berat_penuh_kg": 19.0,
    "status": "NORMAL",
    "last_updated": 1750000000000,
    "last_tare_time": 1749900000000
  },

  "control": {
    "mute": false,
    "tare_trigger": false,
    "threshold_kg": 1.5,
    "threshold_persen": 10
  },

  "system": {
    "wifi_status": "connected",
    "last_seen": 1750000000000,
    "ip_address": "192.168.1.100",
    "firmware_version": "1.2.0",
    "uptime_seconds": 86400
  },

  "devices": {
    "{device_id}": {
      "fcm_token": "fxyz123_token_here",
      "platform": "android",
      "last_active": 1750000000000
    }
  },

  "history": {
    "{timestamp}": {
      "berat_kg": 8.3,
      "persentase": 65.4,
      "status": "NORMAL"
    }
  }
}
```

**Keterangan Setiap Node:**

| Path                      | Tipe Data   | Ditulis Oleh  | Dibaca Oleh       | Deskripsi                                      |
|---------------------------|-------------|---------------|-------------------|------------------------------------------------|
| `/galon/berat_kg`         | Float       | ESP32         | Flutter           | Berat sisa air saat ini dalam kg               |
| `/galon/persentase`       | Float       | ESP32         | Flutter           | Persentase sisa air (0–100)                    |
| `/galon/berat_penuh_kg`   | Float       | ESP32/Flutter | ESP32 & Flutter   | Referensi berat galon penuh untuk kalkulasi    |
| `/galon/status`           | String      | ESP32         | Flutter & FCM     | Enum: "NORMAL", "WARNING", "CRITICAL"          |
| `/galon/last_updated`     | Timestamp   | ESP32         | Flutter           | Unix timestamp (ms) pembaruan data terakhir    |
| `/galon/last_tare_time`   | Timestamp   | ESP32         | Flutter           | Timestamp tare terakhir berhasil dilakukan     |
| `/control/mute`           | Boolean     | Flutter       | ESP32             | `true` = buzzer & LED dimatikan                |
| `/control/tare_trigger`   | Boolean     | Flutter       | ESP32             | `true` = ESP32 eksekusi tare, lalu reset ke `false` |
| `/control/threshold_kg`   | Float       | Flutter       | ESP32             | Batas berat (kg) untuk memicu status CRITICAL  |
| `/system/wifi_status`     | String      | ESP32         | Flutter           | Status koneksi WiFi ESP32                      |
| `/system/last_seen`       | Timestamp   | ESP32         | Flutter           | Heartbeat terakhir ESP32 (untuk deteksi offline) |
| `/devices/{id}/fcm_token` | String      | Flutter       | Cloud Functions   | Token FCM perangkat untuk push notification    |
| `/history/{timestamp}`    | Object      | ESP32         | Flutter (opsional)| Log historis pembacaan sensor                  |

---

## 6. NON-FUNCTIONAL REQUIREMENTS

### 6.1 Keandalan (Reliability)

| ID    | Requirement                                                                                    | Target          |
|-------|------------------------------------------------------------------------------------------------|-----------------|
| NFR-01 | ESP32 harus mampu melakukan **auto-reconnect WiFi** dalam waktu ≤ 30 detik setelah koneksi terputus | ≤ 30 detik    |
| NFR-02 | ESP32 harus mampu melakukan **auto-reconnect Firebase** tanpa memerlukan restart perangkat     | Otomatis        |
| NFR-03 | Saat WiFi/Firebase offline, **logika alarm lokal (buzzer & LED) tetap berjalan** secara mandiri | Tanpa gangguan |
| NFR-04 | Aplikasi Flutter harus menampilkan **indikator "Perangkat Offline"** jika `last_seen` > 30 detik dari waktu sekarang | Akurasi 100% |
| NFR-05 | Seluruh data sensor yang tertunda saat offline **tidak di-buffer** (data lama tidak relevan); hanya data terbaru yang dikirim saat reconnect | — |

**Implementasi Auto-Reconnect ESP32:**
```cpp
void checkAndReconnect() {
  if (WiFi.status() != WL_CONNECTED) {
    WiFi.reconnect();
    delay(5000);
  }
  if (!Firebase.ready()) {
    Firebase.begin(&config, &auth);
  }
}
// Panggil checkAndReconnect() setiap loop
```

---

### 6.2 Performa & Latensi

| ID     | Requirement                                                                                    | Target          |
|--------|------------------------------------------------------------------------------------------------|-----------------|
| NFR-06 | Latensi end-to-end data berat dari ESP32 ke tampilan aplikasi Flutter                          | **≤ 2 detik**   |
| NFR-07 | Latensi eksekusi perintah kontrol dari Flutter ke ESP32 (mute, tare, threshold)                | **≤ 3 detik**   |
| NFR-08 | Waktu muat awal aplikasi (cold start) hingga data pertama tampil di dashboard                  | **≤ 5 detik**   |
| NFR-09 | Interval polling/stream sensor ESP32 dalam kondisi normal                                      | **2 detik**     |
| NFR-10 | Interval polling/stream sensor ESP32 dalam kondisi CRITICAL                                    | **500ms**       |

---

### 6.3 Keamanan (Security)

**Firebase Security Rules (Realtime Database):**

```json
{
  "rules": {
    "galon": {
      ".read": "auth != null",
      ".write": "auth != null && auth.token.role === 'device'"
    },
    "control": {
      ".read": "auth != null && auth.token.role === 'device'",
      ".write": "auth != null && auth.token.role === 'user'"
    },
    "system": {
      ".read": "auth != null",
      ".write": "auth != null && auth.token.role === 'device'"
    },
    "devices": {
      "$device_id": {
        ".read": "auth != null && auth.uid === $device_id",
        ".write": "auth != null && auth.uid === $device_id"
      }
    },
    "history": {
      ".read": "auth != null",
      ".write": "auth != null && auth.token.role === 'device'"
    }
  }
}
```

| ID     | Requirement                                                                                    | Prioritas |
|--------|------------------------------------------------------------------------------------------------|-----------|
| NFR-11 | ESP32 menggunakan **Firebase Authentication** dengan metode **Anonymous Auth** atau **Custom Token** | HIGH |
| NFR-12 | Aplikasi Flutter menggunakan **Firebase Authentication** (Google Sign-In atau Anonymous)       | HIGH      |
| NFR-13 | Hanya perangkat dengan role `device` yang dapat menulis ke `/galon/` dan `/system/`            | HIGH      |
| NFR-14 | Hanya pengguna terautentikasi yang dapat menulis ke `/control/`                                | HIGH      |
| NFR-15 | Token FCM tidak diekspos di sisi client yang tidak relevan                                     | MEDIUM    |

---

### 6.4 Efisiensi Daya & Background Process

| ID     | Requirement                                                                                    | Prioritas |
|--------|------------------------------------------------------------------------------------------------|-----------|
| NFR-16 | Background service Flutter untuk mendengarkan alarm hanya berjalan saat dibutuhkan (tidak terus aktif) | HIGH |
| NFR-17 | Gunakan **FCM push notification** sebagai mekanisme utama wake-up saat aplikasi tertutup, bukan polling background | HIGH |
| NFR-18 | Firebase RTDB listener menggunakan **event-driven** (stream), bukan polling berkala, untuk mengurangi konsumsi baterai | HIGH |
| NFR-19 | Background service dihentikan otomatis setelah alarm dihentikan pengguna                       | MEDIUM    |

---

## 7. ESTIMASI TIMELINE & MILESTONES

### Overview Roadmap

```
FASE 1          FASE 2          FASE 3          FASE 4
(Minggu 1-2)   (Minggu 3-4)   (Minggu 5-6)   (Minggu 7-8)
     │               │               │               │
     ▼               ▼               ▼               ▼
Migrasi ESP32   UI Dasar        Integrasi       Testing &
ke Firebase     Flutter         Alarm &         UAT
                                Background
```

---

### FASE 1 — Migrasi ESP32 ke Firebase *(Estimasi: 2 minggu)*

**Tujuan:** Firmware ESP32 dapat berkomunikasi dua arah dengan Firebase RTDB.

| Milestone | Task                                                              | Estimasi |
|-----------|-------------------------------------------------------------------|----------|
| M1.1      | Setup proyek Firebase (RTDB, Authentication, generate Service Account) | 1 hari |
| M1.2      | Install & konfigurasi library `Firebase-ESP-Client` di Arduino IDE / PlatformIO | 1 hari |
| M1.3      | Implementasi koneksi WiFi + autentikasi ESP32 ke Firebase         | 1 hari   |
| M1.4      | Implementasi write data sensor (berat, persentase, status) ke RTDB | 2 hari  |
| M1.5      | Implementasi stream listener untuk path `/control/` (mute, tare, threshold) | 2 hari |
| M1.6      | Implementasi logika auto-reconnect WiFi dan Firebase              | 1 hari   |
| M1.7      | Implementasi remote tare dan threshold dinamis                    | 2 hari   |
| M1.8      | Testing & verifikasi data di Firebase Console                     | 2 hari   |

**Deliverable Fase 1:** Firmware ESP32 yang stabil, terkoneksi dengan Firebase, dan dapat dikontrol dari Firebase Console secara manual.

---

### FASE 2 — UI Dasar Flutter *(Estimasi: 2 minggu)*

**Tujuan:** Aplikasi Flutter dapat menampilkan data real-time dan mengirim perintah kontrol.

| Milestone | Task                                                              | Estimasi |
|-----------|-------------------------------------------------------------------|----------|
| M2.1      | Setup proyek Flutter + integrasi `firebase_core`, `firebase_database` | 1 hari |
| M2.2      | Implementasi Firebase Authentication di aplikasi Flutter          | 1 hari   |
| M2.3      | Desain dan implementasi halaman Dashboard Utama (gauge, persentase, status) | 3 hari |
| M2.4      | Implementasi Firebase RTDB stream listener untuk data real-time   | 1 hari   |
| M2.5      | Implementasi halaman Kontrol Panel (tombol mute, tare, input threshold) | 2 hari |
| M2.6      | Implementasi indikator status koneksi alat IoT (Online/Offline)   | 1 hari   |
| M2.7      | Testing UI dan koneksi dengan ESP32 secara end-to-end             | 3 hari   |

**Deliverable Fase 2:** Aplikasi Flutter fungsional yang menampilkan data sensor dan dapat mengontrol ESP32 dari jarak jauh.

---

### FASE 3 — Integrasi Alarm & Background Service *(Estimasi: 2 minggu)*

**Tujuan:** Alarm ponsel berbunyi saat kondisi kritis, baik saat aplikasi terbuka maupun tertutup.

| Milestone | Task                                                              | Estimasi |
|-----------|-------------------------------------------------------------------|----------|
| M3.1      | Integrasi `just_audio` / `audioplayers` untuk alarm lokal foreground | 2 hari |
| M3.2      | Implementasi logika trigger alarm berdasarkan status Firebase RTDB | 1 hari  |
| M3.3      | Implementasi tombol "Stop Alarm" dan sinkronisasi mute ke Firebase | 1 hari  |
| M3.4      | Setup FCM di Firebase Console + konfigurasi Android & iOS         | 1 hari   |
| M3.5      | Integrasi `firebase_messaging` di Flutter                         | 1 hari   |
| M3.6      | Implementasi `flutter_local_notifications` dengan notification channel prioritas tinggi | 2 hari |
| M3.7      | Setup trigger FCM (via Firebase Cloud Functions atau ESP32 HTTP)  | 2 hari   |
| M3.8      | Implementasi `flutter_background_service` untuk alarm saat app di-background | 2 hari |
| M3.9      | Testing alarm di berbagai kondisi (foreground, background, layar terkunci) | 2 hari |

**Deliverable Fase 3:** Sistem alarm lengkap yang berfungsi di semua kondisi aplikasi.

---

### FASE 4 — Testing & UAT *(Estimasi: 2 minggu)*

**Tujuan:** Memastikan seluruh sistem berfungsi handal di lingkungan nyata.

| Milestone | Task                                                              | Estimasi |
|-----------|-------------------------------------------------------------------|----------|
| M4.1      | **Unit Testing** — Pengujian tiap fungsi ESP32 (baca sensor, kirim Firebase, listener) | 2 hari |
| M4.2      | **Integration Testing** — Pengujian alur data ESP32 → Firebase → Flutter secara end-to-end | 2 hari |
| M4.3      | **Stress Test** — Simulasi koneksi WiFi terputus dan reconnect berulang | 1 hari |
| M4.4      | **Performance Test** — Pengukuran latensi aktual data dan perintah kontrol | 1 hari |
| M4.5      | **UAT (User Acceptance Testing)** — Pengujian oleh pengguna akhir (Staf, Supervisor) di lokasi nyata | 3 hari |
| M4.6      | **Bug Fix** berdasarkan temuan UAT                                | 2 hari   |
| M4.7      | Dokumentasi akhir (README, API reference, user manual singkat)    | 1 hari   |
| M4.8      | **Rilis v1.0.0** — Deploy ke Firebase Production + distribusi APK | 1 hari   |

**Deliverable Fase 4:** Sistem yang telah tervalidasi, siap digunakan di lingkungan produksi.

---

## APPENDIX A — Ringkasan Package Flutter

| Package                        | Versi        | Kegunaan                                        |
|--------------------------------|--------------|-------------------------------------------------|
| `firebase_core`                | ^3.x         | Inisialisasi Firebase di Flutter                |
| `firebase_database`            | ^11.x        | Firebase Realtime Database stream & write       |
| `firebase_messaging`           | ^15.x        | Push notification FCM                           |
| `flutter_local_notifications`  | ^18.x        | Notifikasi lokal dengan suara & priority tinggi |
| `just_audio`                   | ^0.9.x       | Playback alarm audio dengan looping             |
| `flutter_background_service`   | ^5.x         | Background service untuk alarm saat app closed  |
| `fl_chart`                     | ^0.69.x      | Chart/gauge animasi persentase air              |
| `percent_indicator`            | ^4.x         | Circular progress bar                           |
| `flutter_riverpod`             | ^2.x         | State management                                |
| `intl`                         | ^0.19.x      | Format tanggal & waktu                          |
| `awesome_dialog`               | ^3.x         | Dialog konfirmasi yang lebih stylish            |

---

## APPENDIX B — Ringkasan Library Arduino/ESP32

| Library                        | Sumber/Author | Kegunaan                                         |
|--------------------------------|---------------|--------------------------------------------------|
| `HX711`                        | bogde         | Pembacaan sensor Load Cell via driver HX711      |
| `Firebase-ESP-Client`          | mobizt        | Koneksi ESP32 ke Firebase RTDB (baca/tulis/stream)|
| `WiFi.h`                       | Arduino Core  | Manajemen koneksi WiFi ESP32                     |
| `Preferences.h`                | Arduino Core  | Penyimpanan kalibrasi & konfigurasi di NVS Flash |
| `Ticker.h`                     | Arduino Core  | Timer non-blocking untuk LED blink & buzzer      |
| `HTTPClient.h`                 | Arduino Core  | HTTP request untuk trigger FCM (opsional)        |
| `ArduinoJson`                  | bblanchon     | Parsing & serialisasi JSON untuk payload Firebase|

---

## APPENDIX C — Glossary

| Istilah          | Definisi                                                                     |
|------------------|------------------------------------------------------------------------------|
| **Tare**         | Proses mereset titik nol sensor berat (menganggap berat saat ini sebagai 0)  |
| **HX711**        | IC amplifier dan ADC khusus untuk sensor berat (Load Cell)                   |
| **FCM**          | Firebase Cloud Messaging — layanan push notification dari Google/Firebase    |
| **RTDB**         | Realtime Database — database Firebase yang mendukung sinkronisasi real-time  |
| **Threshold**    | Nilai ambang batas berat minimum sebelum sistem memicu alarm kritis          |
| **Mute**         | Perintah untuk menonaktifkan buzzer dan LED lokal pada perangkat ESP32       |
| **Background Service** | Proses aplikasi yang berjalan di latar belakang meski aplikasi tidak terlihat |
| **Heads-Up Notification** | Notifikasi yang muncul di bagian atas layar meski layar terkunci       |

---

*Dokumen ini merupakan living document dan akan diperbarui seiring perkembangan proyek. Setiap perubahan signifikan harus didokumentasikan di bagian Document Control dengan versi dan tanggal yang diperbarui.*

---

**© 2026 — Tim Pengembang Smart Galon Monitor | Versi 1.0.0**
