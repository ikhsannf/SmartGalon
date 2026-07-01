#include "alarm_handler.h"
#include "config.h"
#include "sensor.h"

// Global definition
bool alarmMuted = false;

// FreeRTOS Task untuk alarm di Core 1
static void alertTask(void *pvParameters) {
  while (true) {
    unsigned long now = millis();
    
    if (currentStatus == STATUS_TARE) {
      // Selama TARE, serahkan kontrol sepenuhnya ke fungsi performTare()
      vTaskDelay(pdMS_TO_TICKS(50));
      continue;
    }

    if (alarmMuted) {
      digitalWrite(LED_PIN, LOW);
      digitalWrite(BUZZER_PIN, LOW);
    } 
    else if (currentStatus == STATUS_EMPTY) {
      // 1. STATUS_EMPTY (Kritis, Air Habis): LED solid, Buzzer "tit-tit" ganda
      digitalWrite(LED_PIN, HIGH);
      
      // Siklus 2.1 detik (Beep 200ms, Diam 200ms, Beep 200ms, Diam 1500ms)
      unsigned long cycle = now % 2100;
      if (cycle < 200) {
        digitalWrite(BUZZER_PIN, HIGH);
      } else if (cycle >= 200 && cycle < 400) {
        digitalWrite(BUZZER_PIN, LOW);
      } else if (cycle >= 400 && cycle < 600) {
        digitalWrite(BUZZER_PIN, HIGH);
      } else {
        digitalWrite(BUZZER_PIN, LOW);
      }
    } 
    else if (currentStatus == STATUS_NEAR_EMPTY) {
      // 2. STATUS_NEAR_EMPTY (Hampir Habis): LED berkedip lambat (1Hz), Buzzer mati
      unsigned long cycle = now % 1000;
      if (cycle < 500) {
        digitalWrite(LED_PIN, HIGH);
      } else {
        digitalWrite(LED_PIN, LOW);
      }
      digitalWrite(BUZZER_PIN, LOW);
    } 
    else {
      // 3. STATUS_NORMAL & STATUS_NEW_GALLON: LED mati, Buzzer mati
      digitalWrite(LED_PIN, LOW);
      digitalWrite(BUZZER_PIN, LOW);
    }

    vTaskDelay(pdMS_TO_TICKS(20)); // Cek setiap 20ms agar timing stabil
  }
}

// Menginisialisasi buzzer & LED serta membuat Task
void initAlarmSystem() {
  pinMode(LED_PIN, OUTPUT);
  pinMode(BUZZER_PIN, OUTPUT);
  digitalWrite(LED_PIN, LOW);
  digitalWrite(BUZZER_PIN, LOW);

  xTaskCreatePinnedToCore(
    alertTask,
    "AlertTask",
    2048,
    NULL,
    2, // Prioritas tinggi agar beeping lancar
    NULL,
    1 // Dijalankan di Core 1 bersama loop utama Arduino
  );
  
  Serial.println("[ALARM] Sistem alarm non-blocking aktif di Core 1.");
}

// Fungsi pembantu untuk membunyikan buzzer secara sinkron
void triggerLocalBuzzer(int times) {
  pinMode(BUZZER_PIN, OUTPUT);
  for (int i = 0; i < times; i++) {
    digitalWrite(BUZZER_PIN, HIGH);
    delay(200);
    digitalWrite(BUZZER_PIN, LOW);
    delay(200);
  }
}
