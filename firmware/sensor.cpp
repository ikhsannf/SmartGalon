#include "sensor.h"
#include "HX711.h"
#include <Preferences.h>

// Global variables definitions
ScaleStatus currentStatus = STATUS_NORMAL;
float currentWeightKg = 0.0f;
float currentPercentage = 0.0f;
bool isScaleOffline = false;

// Private variables
static HX711 cells[NUM_SENSORS];
static long tareOffsets[NUM_SENSORS] = {0, 0};
static Preferences preferences;

// Status Flags for event notifications (managed by main loop / handler)
extern bool nearEmptySent;
extern bool emptySent;
extern bool newGallonSent;
extern bool alarmMuted;

// Inisialisasi sensor
bool initSensors() {
  bool success = true;
  for (int i = 0; i < NUM_SENSORS; i++) {
    cells[i].begin(DT_PINS[i], SCK_PINS[i]);
    if (!cells[i].wait_ready_timeout(2000)) {
      Serial.printf("[SENSOR] Gagal mendeteksi Load Cell #%d!\n", i);
      success = false;
    } else {
      Serial.printf("[SENSOR] Load Cell #%d Terkoneksi.\n", i);
    }
  }
  
  if (!success) {
    isScaleOffline = true;
    return false;
  }
  
  isScaleOffline = false;

  // Cek memori flash untuk data Tare
  preferences.begin("scale", false);
  bool hasTare = preferences.getBool("hasTare", false);
  bool forceCalibration = (digitalRead(0) == LOW); // Tahan tombol BOOT saat nyala untuk re-tare

  if (!hasTare || forceCalibration) {
    if (forceCalibration) {
      Serial.println("\n[TARE] >>> Tombol BOOT ditekan! Memaksa kalibrasi ulang... <<<");
    } else {
      Serial.println("\n[TARE] >>> Data Tare tidak ditemukan di memori. Kalibrasi awal... <<<");
    }
    preferences.end();
    performTare();
  } else {
    // Muat data tare dari memori
    tareOffsets[0] = preferences.getLong("tare0", 0);
    tareOffsets[1] = preferences.getLong("tare1", 0);
    preferences.end();
    Serial.println("\n[MEMORY] >>> Mengambil data Tare dari memori Flash <<<");
    Serial.printf("[MEMORY] Tare Offset #0 = %ld\n", tareOffsets[0]);
    Serial.printf("[MEMORY] Tare Offset #1 = %ld\n", tareOffsets[1]);
  }
  return true;
}

// Baca nilai raw rata-rata dari sensor
static long readRawAvg(int idx, int samples = 10) {
  long total = 0;
  int good = 0;
  for (int i = 0; i < samples; i++) {
    unsigned long start = millis();
    while (!cells[idx].is_ready()) {
      if (millis() - start > 100) break;
    }
    if (cells[idx].is_ready()) {
      total += cells[idx].read();
      good++;
    }
  }
  return (good == 0) ? 0 : (total / good);
}

// Hitung berat total dalam kg
float readWeightKg() {
  if (currentStatus == STATUS_TARE) return 0.0f;

  float totalKg = 0.0f;
  for (int i = 0; i < NUM_SENSORS; i++) {
    long raw = readRawAvg(i, 10);
    long tared = raw - tareOffsets[i];
    float gram = (float)tared / DEFAULT_CAL_FACTOR[i];
    float kg = gram / 1000.0f;

    // Redam noise (nilai negatif dibulatkan ke 0)
    float kg_capped = (kg < 0.0f) ? 0.0f : kg;
    totalKg += kg_capped;
  }

  currentWeightKg = totalKg;
  
  // Hitung persentase sisa air
  float pct = (currentWeightKg / FULL_WEIGHT_KG) * 100.0f;
  if (pct > 100.0f) pct = 100.0f;
  currentPercentage = (pct < 0.0f) ? 0.0f : pct;

  return currentWeightKg;
}

// Prosedur Kalibrasi Nol (Tare)
void performTare() {
  ScaleStatus oldStatus = currentStatus;
  currentStatus = STATUS_TARE;
  
  Serial.println("\n[TARE] >>> KOSONGKAN TIMBANGAN! Jangan taruh beban apa pun... <<<");
  
  // LED blinking ditangani di alertTask secara independen berdasarkan STATUS_TARE
  for (int sec = TARE_WAIT_SEC; sec > 0; sec--) {
    Serial.printf("[TARE] Melakukan kalibrasi nol dalam %d...\n", sec);
    delay(1000);
  }
  
  Serial.println("[TARE] Mengukur offset awal...");
  for (int i = 0; i < NUM_SENSORS; i++) {
    tareOffsets[i] = readRawAvg(i, 20);
    Serial.printf("[OK] Tare #%d = %ld\n", i, tareOffsets[i]);
  }

  // Simpan tare offset ke flash NVS
  preferences.begin("scale", false);
  preferences.putLong("tare0", tareOffsets[0]);
  preferences.putLong("tare1", tareOffsets[1]);
  preferences.putBool("hasTare", true);
  preferences.end();
  Serial.println("[MEMORY] Data Tare berhasil disimpan ke memori Flash.");

  // Reset status event notifikasi agar terkirim ulang
  nearEmptySent = false;
  emptySent     = false;
  newGallonSent = false;
  alarmMuted    = false; // Reset mute setelah taruh galon baru

  // Buzzer beeping sukses & LED kedip cepat di alertTask ditangani setelah status di-reset
  // Tapi untuk kepastian respons instan, kita bunyikan langsung
  pinMode(BUZZER_PIN, OUTPUT);
  for (int i = 0; i < 3; i++) {
    digitalWrite(BUZZER_PIN, HIGH);
    digitalWrite(LED_PIN, HIGH);
    delay(100);
    digitalWrite(BUZZER_PIN, LOW);
    digitalWrite(LED_PIN, LOW);
    delay(100);
  }

  Serial.println("\n[OK] Tare selesai! >>> SILAKAN PASANG GALON SEKARANG <<<");
  
  // Berikan waktu 10 detik kepada pengguna untuk menaruh galon sebelum monitoring aktif kembali
  for (int sec = 10; sec > 0; sec--) {
    Serial.printf("[PERSIAPAN] Memulai pemantauan dalam %d detik...\n", sec);
    digitalWrite(LED_PIN, HIGH); delay(200);
    digitalWrite(LED_PIN, LOW);  delay(800);
  }

  currentStatus = STATUS_NORMAL;
}

// Cek jika tombol fisik BOOT ditekan untuk kalibrasi ulang manual
void checkPhysicalTareButton() {
  if (digitalRead(0) == LOW) {
    delay(500); // Debounce
    if (digitalRead(0) == LOW) {
      Serial.println("\n[TARE] >>> Tombol BOOT ditekan! Memulai kalibrasi ulang... <<<");
      performTare();
    }
  }
}
