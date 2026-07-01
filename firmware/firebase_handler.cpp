#include "firebase_handler.h"
#include "config.h"
#include "secrets.h"
#include "sensor.h"
#include "network_handler.h"

// Firebase library files
#include <Firebase_ESP_Client.h>
#include <addons/TokenHelper.h>
#include <addons/RTDBHelper.h>

// Global variable definition (defaults to empty threshold)
float firebaseThresholdKg = EMPTY_THRESH_KG;

// Private Firebase structures
static FirebaseData fbdo_stream;
static FirebaseData fbdo_write;
static FirebaseAuth auth;
static FirebaseConfig config;
static bool isFirebaseReady = false;

// Forward declaration of stream callback
static void streamCallback(FirebaseStream data);
static void streamTimeoutCallback(bool timeout);

// Inisialisasi Firebase & Stream Listener
void initFirebaseConnection() {
  Serial.println("[FIREBASE] Memulai koneksi Firebase...");

  // Konfigurasi Database URL dan API Key
  config.database_url = FIREBASE_HOST;
  config.api_key = FIREBASE_AUTH;

  // Lakukan Anonymous Authentication (Pendaftaran Tanpa Akun)
  Serial.println("[FIREBASE] Mencoba Anonymous Sign-In...");
  auth.user.email = "";
  auth.user.password = "";

  // Assign token helper untuk menangani auto-token-generation
  config.token_status_callback = tokenStatusCallback;

  // Mulai Firebase Client
  Firebase.begin(&config, &auth);
  Firebase.reconnectWiFi(true);

  // Tunggu hingga autentikasi selesai (timeout 10 detik)
  unsigned long start = millis();
  while (!Firebase.ready() && millis() - start < 10000) {
    delay(200);
    Serial.print(".");
  }

  if (Firebase.ready()) {
    isFirebaseReady = true;
    Serial.println("\n[FIREBASE] Berhasil Terkoneksi & Terautentikasi!");

    // Set Up Stream Listener pada node /control/ secara asinkron
    if (Firebase.RTDB.beginStream(&fbdo_stream, "/control")) {
      Firebase.RTDB.setStreamCallback(&fbdo_stream, streamCallback, streamTimeoutCallback);
      Serial.println("[FIREBASE] Stream listener untuk '/control' aktif.");
    } else {
      Serial.printf("[FIREBASE] Gagal memulai stream: %s\n", fbdo_stream.errorReason().c_str());
    }

    // Set nilai default threshold di Firebase jika belum ada
    Firebase.RTDB.setFloat(&fbdo_write, "/control/threshold_kg", EMPTY_THRESH_KG);
    Firebase.RTDB.setBool(&fbdo_write, "/control/mute", false);
    Firebase.RTDB.setBool(&fbdo_write, "/control/tare_trigger", false);
  } else {
    isFirebaseReady = false;
    Serial.println("\n[FIREBASE] Gagal Terkoneksi. Akan mencoba reconnect secara asinkron.");
  }
}

// Cek status koneksi Firebase secara berkala
void checkFirebaseConnection() {
  if (!isWifiConnected) {
    isFirebaseReady = false;
    return;
  }

  if (!Firebase.ready()) {
    isFirebaseReady = false;
    static unsigned long lastFbReconnect = 0;
    if (millis() - lastFbReconnect > 10000) { // Coba reconnect tiap 10 detik
      lastFbReconnect = millis();
      Serial.println("[FIREBASE] Mencoba re-koneksi...");
      Firebase.begin(&config, &auth);
    }
  } else {
    isFirebaseReady = true;
  }
}

// Handler stream callback yang terpanggil otomatis saat node /control/ berubah
static void streamCallback(FirebaseStream data) {
  Serial.printf("[FIREBASE] Stream data: Path=%s, Type=%s, Value=%s\n", 
                data.dataPath().c_str(), 
                data.dataType().c_str(), 
                data.value().c_str());

  if (data.dataPath() == "/mute") {
    if (data.dataType() == "boolean") {
      alarmMuted = data.boolData();
      Serial.printf("[FIREBASE] Status alarmMuted di-update ke: %s\n", alarmMuted ? "MUTED" : "UNMUTED");
    }
  }
  else if (data.dataPath() == "/tare_trigger") {
    if (data.dataType() == "boolean" && data.boolData() == true) {
      Serial.println("[FIREBASE] Perintah Remote Tare diterima!");
      performTare();
      
      // Matikan kembali trigger tare di database setelah eksekusi selesai
      FirebaseJson json;
      json.set("tare_trigger", false);
      
      // Update data timestamp tare terakhir ke Firebase
      unsigned long nowMs = millis(); // Kita pakai uptime sebagai timestamp atau update_time
      Firebase.RTDB.setBool(&fbdo_write, "/control/tare_trigger", false);
      
      struct tm timeinfo;
      if (getLocalTime(&timeinfo)) {
        time_t rawtime = mktime(&timeinfo);
        // Tulis last_tare_time dalam format Unix timestamp (milidetik)
        Firebase.RTDB.setDouble(&fbdo_write, "/galon/last_tare_time", (double)rawtime * 1000.0);
      }
    }
  }
  else if (data.dataPath() == "/threshold_kg") {
    if (data.dataType() == "float" || data.dataType() == "int") {
      firebaseThresholdKg = data.floatData();
      Serial.printf("[FIREBASE] Ambang batas kritis di-update ke: %.1f kg\n", firebaseThresholdKg);
    }
  }
}

static void streamTimeoutCallback(bool timeout) {
  if (timeout) {
    Serial.println("[FIREBASE] Stream timeout, mencoba menyambungkan kembali stream...");
  }
}

// Kirim data pembacaan sensor ke Firebase
void uploadSensorData(float weight, float percentage, String status, float fullWeight) {
  if (!isFirebaseReady) return;

  FirebaseJson json;
  json.add("berat_kg", weight);
  json.add("persentase", percentage);
  json.add("status", status);
  json.add("berat_penuh_kg", fullWeight);

  struct tm timeinfo;
  if (getLocalTime(&timeinfo)) {
    time_t rawtime = mktime(&timeinfo);
    json.add("last_updated", (double)rawtime * 1000.0); // dalam milidetik
  }

  // Tulis ke path /galon
  if (!Firebase.RTDB.updateNode(&fbdo_write, "/galon", &json)) {
    Serial.printf("[FIREBASE] Gagal upload sensor: %s\n", fbdo_write.errorReason().c_str());
  }
}

// Kirim data status sistem (heartbeat & diagnosa)
void uploadSystemStatus() {
  if (!isFirebaseReady) return;

  FirebaseJson json;
  json.add("wifi_status", "connected");
  json.add("ip_address", wifiIPAddress);
  json.add("firmware_version", "1.0.0");
  json.add("uptime_seconds", (int)(millis() / 1000));

  struct tm timeinfo;
  if (getLocalTime(&timeinfo)) {
    time_t rawtime = mktime(&timeinfo);
    json.add("last_seen", (double)rawtime * 1000.0);
  }

  // Tulis ke path /system
  if (!Firebase.RTDB.updateNode(&fbdo_write, "/system", &json)) {
    Serial.printf("[FIREBASE] Gagal upload system: %s\n", fbdo_write.errorReason().c_str());
  }
}
