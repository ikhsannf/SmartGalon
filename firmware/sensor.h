#ifndef SENSOR_H
#define SENSOR_H

#include <Arduino.h>
#include "config.h"

// Status skala berat galon
enum ScaleStatus {
  STATUS_NORMAL,
  STATUS_NEW_GALLON,
  STATUS_NEAR_EMPTY,
  STATUS_EMPTY,
  STATUS_TARE
};

// Global variables shared with other modules
extern ScaleStatus currentStatus;
extern float currentWeightKg;
extern float currentPercentage;
extern bool isScaleOffline;

// Function prototypes
bool initSensors();
float readWeightKg();
void performTare();
void checkPhysicalTareButton();

#endif
