#ifndef LEGACY_TELEGRAM_H
#define LEGACY_TELEGRAM_H

#include <Arduino.h>

// Function prototypes
void initLegacyServices();
void sendTelegram(String message);
void sendToSheets(String status, float weight);

#endif
