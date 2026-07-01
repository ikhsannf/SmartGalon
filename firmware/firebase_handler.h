#ifndef FIREBASE_HANDLER_H
#define FIREBASE_HANDLER_H

#include <Arduino.h>

// Dynamic threshold configured from Firebase (defaults to config values)
extern float firebaseThresholdKg;

// Function prototypes
void initFirebaseConnection();
void checkFirebaseConnection();
void uploadSensorData(float weight, float percentage, String status, float fullWeight);
void uploadSystemStatus();

#endif
