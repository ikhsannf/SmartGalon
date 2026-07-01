#ifndef NETWORK_HANDLER_H
#define NETWORK_HANDLER_H

#include <Arduino.h>

// Global network status
extern String wifiIPAddress;
extern bool isWifiConnected;

// Function prototypes
void initWiFi();
void checkWiFiConnection();
String getTimestamp();

#endif
