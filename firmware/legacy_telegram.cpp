#include "legacy_telegram.h"
#include "config.h"
#include "secrets.h"
#include "sensor.h"
#include "network_handler.h"
#include <WiFiClientSecure.h>
#include <HTTPClient.h>
#include <queue>

#if ENABLE_LEGACY_FEATURES

// Struct & Queue untuk pengiriman data asinkron di background
struct NetworkRequest {
  int type; // 0 for Telegram, 1 for Sheets
  String message;
  float weight;
};

static std::queue<NetworkRequest> networkQueue;
static SemaphoreHandle_t queueMutex;
static long lastUpdateId = 0;

// External variable to sync with alarm system
extern bool alarmMuted;

// Inisialisasi offset Telegram Update agar tidak memproses pesan lama sebelum boot
static void initTelegramOffset() {
  if (!isWifiConnected) return;
  
  WiFiClientSecure client;
  client.setInsecure();
  HTTPClient http;
  String url = "https://api.telegram.org/bot" + String(TG_TOKEN) + "/getUpdates?limit=1";
  http.begin(client, url);
  http.setTimeout(5000);
  int httpCode = http.GET();
  if (httpCode == HTTP_CODE_OK) {
    String payload = http.getString();
    int updateIdPos = payload.lastIndexOf("\"update_id\":");
    if (updateIdPos != -1) {
      int commaPos = payload.indexOf(",", updateIdPos);
      if (commaPos != -1) {
        String idStr = payload.substring(updateIdPos + 12, commaPos);
        idStr.trim();
        lastUpdateId = idStr.toInt();
        Serial.printf("[TELEGRAM] Offset inisialisasi: %ld\n", lastUpdateId);
      }
    }
  }
  http.end();
}

// Cek perintah masuk dari Telegram
static void checkTelegramUpdates() {
  if (!isWifiConnected) return;

  WiFiClientSecure client;
  client.setInsecure();

  HTTPClient http;
  String url = "https://api.telegram.org/bot" + String(TG_TOKEN) + "/getUpdates?limit=5";
  if (lastUpdateId > 0) {
    url += "&offset=" + String(lastUpdateId + 1);
  }

  http.begin(client, url);
  http.setTimeout(5000);
  int httpCode = http.GET();

  if (httpCode == HTTP_CODE_OK) {
    String payload = http.getString();
    
    // Cari "update_id" untuk menggeser offset pembacaan berikutnya
    int updateIdPos = payload.lastIndexOf("\"update_id\":");
    if (updateIdPos != -1) {
      int commaPos = payload.indexOf(",", updateIdPos);
      if (commaPos != -1) {
        String idStr = payload.substring(updateIdPos + 12, commaPos);
        idStr.trim();
        lastUpdateId = idStr.toInt();
      }
    }

    String lowerPayload = payload;
    lowerPayload.toLowerCase();

    // Deteksi perintah mematikan alarm
    if (lowerPayload.indexOf("\"text\":\"mute\"") != -1 || 
        lowerPayload.indexOf("\"text\":\"/mute\"") != -1 || 
        lowerPayload.indexOf("\"text\":\"matikan\"") != -1 ||
        lowerPayload.indexOf("\"text\":\"diam\"") != -1) {
      if (!alarmMuted) {
        alarmMuted = true;
        Serial.println("[TELEGRAM] Alarm dimatikan (Muted) via Telegram.");
        sendTelegram("🔇 Alarm buzzer dan LED berhasil dinonaktifkan sementara.");
      }
    }
    // Deteksi perintah mengaktifkan kembali alarm
    else if (lowerPayload.indexOf("\"text\":\"unmute\"") != -1 || 
             lowerPayload.indexOf("\"text\":\"/unmute\"") != -1 || 
             lowerPayload.indexOf("\"text\":\"aktifkan\"") != -1 ||
             lowerPayload.indexOf("\"text\":\"hidupkan\"") != -1) {
      if (alarmMuted) {
        alarmMuted = false;
        Serial.println("[TELEGRAM] Alarm diaktifkan kembali (Unmuted) via Telegram.");
        sendTelegram("🔊 Alarm buzzer dan LED diaktifkan kembali.");
      }
    }
  }
  http.end();
}

// URL Encode helper untuk parameter HTTP GET
static String urlEncode(String str) {
  String encodedString = "";
  char c;
  char code0;
  char code1;
  for (int i = 0; i < str.length(); i++) {
    c = str.charAt(i);
    if (c == ' ') {
      encodedString += "%20";
    } else if (isalnum(c)) {
      encodedString += c;
    } else {
      code1 = (c & 0xf) + '0';
      if ((c & 0xf) > 9) {
        code1 = (c & 0xf) - 10 + 'A';
      }
      c = (c >> 4) & 0xf;
      code0 = c + '0';
      if (c > 9) {
        code0 = c - 10 + 'A';
      }
      encodedString += "%";
      encodedString += code0;
      encodedString += code1;
    }
  }
  return encodedString;
}

// Sinkronisasi Telegram (Blocking API)
static void sendTelegramSync(String message) {
  if (!isWifiConnected) return;
  
  WiFiClientSecure client;
  client.setInsecure();
  
  HTTPClient http;
  String url = "https://api.telegram.org/bot" + String(TG_TOKEN) + "/sendMessage";
  
  http.begin(client, url);
  http.setTimeout(10000);
  http.addHeader("Content-Type", "application/json; charset=utf-8");
  
  String payload = "{\"chat_id\":\"" + String(TG_CHAT_ID) + "\",\"text\":\"" + message + "\"}";
  
  int httpResponseCode = http.POST(payload);
  if (httpResponseCode > 0) {
    Serial.printf("[TELEGRAM] Berhasil dikirim, Response: %d\n", httpResponseCode);
  } else {
    Serial.printf("[TELEGRAM] Gagal mengirim, Error: %s\n", http.errorToString(httpResponseCode).c_str());
  }
  http.end();
}

// Sinkronisasi Google Sheets (Blocking API)
static void sendToSheetsSync(String status, float weight) {
  if (!isWifiConnected) return;
  
  WiFiClientSecure client;
  client.setInsecure();
  
  HTTPClient http;
  String timestamp = getTimestamp();
  String url = String(GSHEET_URL) + "?timestamp=" + urlEncode(timestamp) + 
               "&berat=" + String(weight, 3) + 
               "&status=" + urlEncode(status);
  
  Serial.print("[SHEETS] Mengirim data ke Google Sheets...");
  http.setFollowRedirects(HTTPC_STRICT_FOLLOW_REDIRECTS);
  http.begin(client, url);
  http.setTimeout(15000);
  
  int httpResponseCode = http.GET();
  if (httpResponseCode > 0) {
    String payload = http.getString();
    Serial.printf(" Response: %d\n", httpResponseCode);
    Serial.println("[SHEETS] Payload: " + payload);
  } else {
    Serial.printf(" Gagal, Error: %s\n", http.errorToString(httpResponseCode).c_str());
  }
  http.end();
}

// Background Task FreeRTOS pada Core 0 untuk pengiriman data (FIFO)
static void networkWriteTask(void *pvParameters) {
  while (true) {
    NetworkRequest req;
    bool hasRequest = false;

    if (xSemaphoreTake(queueMutex, portMAX_DELAY) == pdTRUE) {
      if (!networkQueue.empty()) {
        req = networkQueue.front();
        networkQueue.pop();
        hasRequest = true;
      }
      xSemaphoreGive(queueMutex);
    }

    if (hasRequest) {
      if (req.type == 0) {
        sendTelegramSync(req.message);
      } else if (req.type == 1) {
        sendToSheetsSync(req.message, req.weight);
      }
      vTaskDelay(pdMS_TO_TICKS(500));
    } else {
      vTaskDelay(pdMS_TO_TICKS(100));
    }
  }
}

// Background Task FreeRTOS pada Core 0 untuk polling pesan Telegram
static void telegramPollTask(void *pvParameters) {
  while (!isWifiConnected) {
    vTaskDelay(pdMS_TO_TICKS(1000));
  }
  
  initTelegramOffset();

  while (true) {
    checkTelegramUpdates();
    vTaskDelay(pdMS_TO_TICKS(1000));
  }
}

void initLegacyServices() {
  queueMutex = xSemaphoreCreateMutex();
  
  xTaskCreatePinnedToCore(
    networkWriteTask,
    "LegacyWrite",
    8192,
    NULL,
    1,
    NULL,
    0
  );

  xTaskCreatePinnedToCore(
    telegramPollTask,
    "TelegramPoll",
    8192,
    NULL,
    1,
    NULL,
    0
  );
  
  Serial.println("[LEGACY] Layanan Telegram dan GSheets diaktifkan.");
}

void sendTelegram(String message) {
  NetworkRequest req;
  req.type = 0;
  req.message = message;
  
  if (xSemaphoreTake(queueMutex, portMAX_DELAY) == pdTRUE) {
    networkQueue.push(req);
    xSemaphoreGive(queueMutex);
  }
}

void sendToSheets(String status, float weight) {
  NetworkRequest req;
  req.type = 1;
  req.message = status;
  req.weight = weight;
  
  if (xSemaphoreTake(queueMutex, portMAX_DELAY) == pdTRUE) {
    networkQueue.push(req);
    xSemaphoreGive(queueMutex);
  }
}

#else
// Stub functions if disabled
void initLegacyServices() {}
void sendTelegram(String message) {}
void sendToSheets(String status, float weight) {}
#endif
