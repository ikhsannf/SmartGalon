#ifndef CONFIG_H
#define CONFIG_H

// ============================================================
// CONFIGURE FEATURES
// ============================================================
#define ENABLE_LEGACY_FEATURES true // Set to false to disable Telegram/GSheets later

// ============================================================
// HARDWARE PIN MAPPING
// ============================================================
#define LED_PIN 18
#define BUZZER_PIN 23

#define NUM_SENSORS 2
const int DT_PINS[NUM_SENSORS]  = {22, 33};
const int SCK_PINS[NUM_SENSORS] = {32, 25};

// ============================================================
// SENSOR CALIBRATION & THRESHOLDS
// ============================================================
// Scale 0 is negative because of physical orientation
const float DEFAULT_CAL_FACTOR[NUM_SENSORS] = {-16.307f, 14.100f};

const float FULL_WEIGHT_KG  = 21.0f;   // Maximum water + bottle weight
const float EMPTY_THRESH_KG = 1.5f;    // Trigger CRITICAL alarm
const float LOW_THRESH_KG   = 3.5f;    // Trigger WARNING alert
const float HIGH_THRESH_KG  = 18.0f;   // New bottle detection threshold

const int TARE_WAIT_SEC = 5;

// ============================================================
// SYSTEM TIMING CONSTANTS
// ============================================================
const unsigned long LOOP_INTERVAL_MS = 500;
const unsigned long GSHEET_INTERVAL_MS = 3UL * 3600UL * 1000UL; // 3 hours

#endif
