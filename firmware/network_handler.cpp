#include "network_handler.h"
#include <WiFi.h>
#include <time.h>
#include "secrets.h"

// Global variables definitions
String wifiIPAddress = "0.0.0.0";
bool isWifiConnected = false;

// Inisialisasi WiFi
void initWiFi() {
  Serial.printf("[WIFI] Menghubungkan ke %s...\n", WIFI_SSID);
  WiFi.mode(WIFI_STA);
  WiFi.begin(WIFI_SSID, WIFI_PASS);

  unsigned long startAttemptTime = millis();
  
  // Tunggu koneksi dengan timeout 15 detik
  while (WiFi.status() != WL_CONNECTED && millis() - startAttemptTime < 15000) {
    delay(500);
    Serial.print(".");
  }

  if (WiFi.status() == WL_CONNECTED) {
    isWifiConnected = true;
    wifiIPAddress = WiFi.localIP().toString();
    Serial.println("\n[WIFI] Terhubung!");
    Serial.print("[WIFI] IP Address: ");
    Serial.println(wifiIPAddress);

    // Sinkronisasi Waktu via NTP (GMT+7 untuk WIB)
    Serial.println("[NTP] Menyingkronkan waktu...");
    configTime(7 * 3600, 0, "pool.ntp.org", "time.nist.gov");
    
    struct tm timeinfo;
    int retry = 0;
    while (!getLocalTime(&timeinfo) && retry < 10) {
      delay(500);
      Serial.print(".");
      retry++;
    }
    
    if (retry < 10) {
      char timeStringBuff[50];
      strftime(timeStringBuff, sizeof(timeStringBuff), "%Y-%m-%d %H:%M:%S", &timeinfo);
      Serial.printf("\n[NTP] Waktu tersinkronisasi: %s\n", timeStringBuff);
    } else {
      Serial.println("\n[NTP] Gagal sinkronisasi waktu.");
    }
  } else {
    isWifiConnected = false;
    Serial.println("\n[WIFI] Koneksi Timeout! Mencoba reconnect di background loop.");
  }
}

// Cek koneksi berkala (dipanggil di loop utama)
void checkWiFiConnection() {
  static unsigned long lastWiFiCheck = 0;
  unsigned long now = millis();

  // Cek setiap 30 detik
  if (now - lastWiFiCheck >= 30000) {
    lastWiFiCheck = now;
    if (WiFi.status() != WL_CONNECTED) {
      isWifiConnected = false;
      Serial.println("[WIFI] Koneksi terputus. Reconnecting...");
      WiFi.disconnect();
      WiFi.begin(WIFI_SSID, WIFI_PASS);
    } else {
      isWifiConnected = true;
      wifiIPAddress = WiFi.localIP().toString();
    }
  }
}

// Dapatkan waktu saat ini
String getTimestamp() {
  struct tm timeinfo;
  if (!getLocalTime(&timeinfo)) {
    return "N/A";
  }
  char timeStringBuff[50];
  strftime(timeStringBuff, sizeof(timeStringBuff), "%Y-%m-%d %H:%M:%S", &timeinfo);
  return String(timeStringBuff);
}
