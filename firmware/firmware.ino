#include "config.h"
#include "secrets.h"
#include "sensor.h"
#include "network_handler.h"
#include "alarm_handler.h"
#include "firebase_handler.h"
#include "legacy_telegram.h"

// Flags to trigger notification events only once per state change
bool nearEmptySent = false;
bool emptySent     = false;
bool newGallonSent = false;

// Variables for scheduler
static unsigned long lastSensorReadTime = 0;
static unsigned long lastHeartbeatTime = 0;
static unsigned long lastLegacyGSheetTime = 0;

void setup() {
  Serial.begin(115200);
  Serial.println("\n=== SMART GALON MONITOR — FIRMWARE INITIALIZATION ===");

  // 1. Setup Tombol BOOT Fisik (GPIO 0) untuk manual Tare
  pinMode(0, INPUT_PULLUP);

  // 2. Setup Modul Jaringan WiFi & NTP Time Sync
  initWiFi();

  // 3. Setup Modul Sensor & Muat Kalibrasi/Tare
  if (!initSensors()) {
    Serial.println("[ERROR] Sensor gagal diinisialisasi! Memulai mode darurat...");
  }

  // 4. Setup Sistem Alarm Lokal (FreeRTOS AlertTask di Core 1)
  initAlarmSystem();

  // 5. Setup Layanan Legacy Bot Telegram & Google Sheets jika diaktifkan
  #if ENABLE_LEGACY_FEATURES
  initLegacyServices();
  #endif

  // 6. Setup Koneksi Firebase Realtime Database
  initFirebaseConnection();

  // Kirim data diagnosa sistem awal ke Firebase
  uploadSystemStatus();
  
  // Set benchmark waktu awal
  lastSensorReadTime = millis();
  lastHeartbeatTime = millis();
  lastLegacyGSheetTime = millis();

  Serial.println("[SUCCESS] Setup selesai! Memulai pemantauan berat galon...\n");
}

void loop() {
  // A. Pantau WiFi & Firebase secara berkala agar auto-reconnect tetap jalan
  checkWiFiConnection();
  checkFirebaseConnection();

  // B. Pantau tombol BOOT fisik untuk memicu kalibrasi nol secara lokal
  checkPhysicalTareButton();

  unsigned long now = millis();
  
  // Ambil data sensor berdasarkan interval dinamis
  // Normal: 2000ms, Kritis (STATUS_EMPTY): 500ms (Sesuai HW-04)
  unsigned long currentInterval = (currentStatus == STATUS_EMPTY) ? 500 : LOOP_INTERVAL_MS;

  if (now - lastSensorReadTime >= currentInterval) {
    lastSensorReadTime = now;

    // 1. Baca data timbangan dalam kg (dan hitung persentase sisa)
    float berat = readWeightKg();
    float persen = currentPercentage;

    // 2. Evaluasi Status Galon (NORMAL, WARNING, CRITICAL, NEW_GALLON)
    String statusStr = "NORMAL";
    
    // Gunakan firebaseThresholdKg yang dinamis dari aplikasi/Firebase
    float emptyThreshold = firebaseThresholdKg;
    float warningThreshold = emptyThreshold + 2.0f; // Default warning 2kg di atas kritis

    if (berat < emptyThreshold) {
      currentStatus = STATUS_EMPTY;
      statusStr = "CRITICAL";

      // Trigger event notification (hanya kirim sekali saat pertama masuk status)
      if (!emptySent) {
        // Kirim notifikasi Firebase
        uploadSensorData(berat, persen, statusStr, FULL_WEIGHT_KG);

        #if ENABLE_LEGACY_FEATURES
        String msg = "🚨 Darurat! Air galon sudah habis. Harap segera diganti. Sisa " + String(berat, 1) + " kg (" + String(persen, 0) + "%).";
        sendTelegram(msg);
        sendToSheets("HABIS", berat);
        #endif

        emptySent = true;
        nearEmptySent = true; // Kunci agar status warning tidak terkirim setelah habis
        newGallonSent = false;
      }
    } 
    else if (berat < warningThreshold) {
      currentStatus = STATUS_NEAR_EMPTY;
      statusStr = "WARNING";

      if (!nearEmptySent) {
        uploadSensorData(berat, persen, statusStr, FULL_WEIGHT_KG);

        #if ENABLE_LEGACY_FEATURES
        String msg = "⚠️ Peringatan! Air galon hampir habis. Sisa " + String(berat, 1) + " kg (" + String(persen, 0) + "%).";
        sendTelegram(msg);
        sendToSheets("HAMPIR HABIS", berat);
        #endif

        nearEmptySent = true;
        emptySent = false; // Reset state empty agar jika air berkurang lagi langsung kirim
        newGallonSent = false;
      }
    } 
    else if (berat > HIGH_THRESH_KG) {
      currentStatus = STATUS_NEW_GALLON;
      statusStr = "NORMAL"; // Status utama tetap NORMAL secara operasional
      alarmMuted = false;   // Nyalakan kembali alarm otomatis saat galon diganti baru

      if (!newGallonSent) {
        uploadSensorData(berat, persen, statusStr, FULL_WEIGHT_KG);

        #if ENABLE_LEGACY_FEATURES
        String msg = "✅ Galon baru telah dipasang. Selamat menikmati air segar!";
        sendTelegram(msg);
        sendToSheets("BARU DIGANTI", berat);
        #endif

        newGallonSent = true;
        nearEmptySent = false;
        emptySent = false;
      }
    } 
    else {
      currentStatus = STATUS_NORMAL;
      statusStr = "NORMAL";
      
      // Reset flags jika berat air berada di kisaran normal tengah
      if (newGallonSent) {
        newGallonSent = false;
      }
    }

    // 3. Upload data sensor berkala ke Firebase RTDB
    uploadSensorData(berat, persen, statusStr, FULL_WEIGHT_KG);

    // Debug output di serial console
    Serial.printf("[MONITOR] Berat: %5.2f kg | Sisa: %5.1f%% | Status: %s | Mute: %s\n", 
                  berat, persen, statusStr.c_str(), alarmMuted ? "YA" : "TIDAK");
  }

  // C. Upload status sistem (Heartbeat) ke Firebase setiap 10 detik (NFR-04/05)
  if (now - lastHeartbeatTime >= 10000) {
    lastHeartbeatTime = now;
    uploadSystemStatus();
  }

  // D. Kirim log periodik Sheets (tiap 3 Jam) jika fitur legacy aktif
  #if ENABLE_LEGACY_FEATURES
  if (now - lastLegacyGSheetTime >= GSHEET_INTERVAL_MS) {
    lastLegacyGSheetTime = now;
    sendToSheets("MONITORING", currentWeightKg);
  }
  #endif

  // Berikan jeda kecil agar scheduler kernel FreeRTOS berjalan optimal
  yield();
}
